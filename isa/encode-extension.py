import ast
import operator
from pathlib import Path
import re
import shlex
import subprocess
import sys
import tempfile


REGISTER_FIELDS = {"rd": 0, "p_rd_p": 0, "rs1": 1, "p_rs1_p": 1, "rs2": 2, "p_rs2_p": 2}
REGISTERS = {f"x{n}": n for n in range(32)}
REGISTERS.update(zip(
    "zero ra sp gp tp t0 t1 t2 s0 s1 a0 a1 a2 a3 a4 a5 a6 a7 s2 s3 s4 s5 s6 s7 s8 s9 s10 s11 t3 t4 t5 t6".split(),
    range(32),
))
REGISTERS["fp"] = 8
EXPRESSION_OPERATIONS = {
    ast.BitAnd: operator.and_, ast.BitOr: operator.or_,
    ast.RShift: operator.rshift, ast.LShift: operator.lshift,
}
STATEMENT = re.compile(r"^(\s*(?:[\w.$]+:\s*)*)([a-z][\w.]*)\s+(.+?)\s*$")
MEMORY_OPERANDS = re.compile(r"([a-z][a-z0-9]*),\s*0?\(([a-z][a-z0-9]*)\)")


def value(node):
    if isinstance(node, ast.Constant) and type(node.value) is int:
        return node.value
    if isinstance(node, ast.UnaryOp) and isinstance(node.op, ast.USub):
        return -value(node.operand)
    if isinstance(node, ast.BinOp) and type(node.op) in EXPRESSION_OPERATIONS:
        return EXPRESSION_OPERATIONS[type(node.op)](value(node.left), value(node.right))
    raise ValueError("Unsupported immediate expression")


def packed_operand(field, mnemonic, operand):
    if field in REGISTER_FIELDS:
        operand = REGISTERS[operand]
        if field.startswith("p_"):
            if operand % 2:
                raise ValueError("Register pair requires an even register")
            operand >>= 1
        return operand

    operand = value(ast.parse(operand, mode="eval").body)
    if mnemonic == "sati" or mnemonic.startswith("psati."):
        operand -= 1
    if field == "p_imm10":
        if not -512 <= operand <= 511:
            raise ValueError("Signed 10-bit immediate out of range")
        operand &= 0x3ff
        if mnemonic.startswith("plui."):
            operand = (operand >> 1) | ((operand & 1) << 9)
        else:
            operand = ((operand & 0x1ff) << 1) | (operand >> 9)
    return operand


def packed_encoder(catalogue, fields, xlen):
    instructions = {
        name: row for name, row in catalogue.items()
        if {"rv_p", f"rv{xlen}_p"}.intersection(row["extension"])
    }
    for name, row in tuple(instructions.items()):
        if name.endswith(f"_rv{xlen}"):
            instructions[name.rsplit("_", 1)[0]] = row

    def encode(mnemonic, operands):
        row = instructions.get(mnemonic.replace(".", "_"))
        if row is None:
            return None

        operands = [operand.strip() for operand in operands.split(",")]
        variable_fields = sorted(row["variable_fields"], key=lambda field: REGISTER_FIELDS.get(field, 3))
        word = int(row["match"], 16)
        if len(variable_fields) != len(operands):
            raise ValueError(f"Expected {len(variable_fields)} operands")
        for field, operand in zip(variable_fields, operands):
            hi, lo = fields[field]
            width = hi - lo + 1
            operand = packed_operand(field, mnemonic, operand)
            if not -(1 << (width - 1)) <= operand < 1 << width:
                raise ValueError(f"{field} out of range")
            word |= (operand & ((1 << width) - 1)) << lo
        return word

    return encode


def zalasr_encoder(catalogue):
    def encode(mnemonic, operands):
        name, _, suffix = mnemonic.partition(".")
        if name not in ("lb", "lh", "lw", "ld", "sb", "sh", "sw", "sd"):
            return None
        load = name.startswith("l")
        order = "aq" if load else "rl"
        if suffix not in (order, "aqrl"):
            return None
        match = MEMORY_OPERANDS.fullmatch(operands)
        if match is None:
            raise ValueError("Zalasr requires a zero offset")
        data, address = map(REGISTERS.__getitem__, match.groups())
        word = int(catalogue[f"{name}_{order}"]["match"], 16)
        word |= address << 15
        word |= data << (7 if load else 20)
        if suffix == "aqrl":
            word |= 1 << (25 if load else 26)
        return word

    return encode


def rvo_encoder(catalogue, fields):
    row = catalogue["o_add"]

    def encode(mnemonic, operands):
        if mnemonic != "o.add":
            return None
        rd, rs1, rs2 = (REGISTERS[operand.strip()] for operand in operands.split(","))
        word = int(row["match"], 16)
        for field, register in zip(("rd", "rs1", "rs2"), (rd, rs1, rs2)):
            word |= register << fields[field][1]
        return word

    return encode


def rewrite(source, extension, encode):
    output = []
    replacements = 0
    for line in source.splitlines():
        body, _, _ = line.partition("#")
        if body.strip() == f".option arch, +{extension}":
            continue
        statements = []
        for statement in body.split(";"):
            match = STATEMENT.fullmatch(statement)
            if match:
                label, mnemonic, operands = match.groups()
                try:
                    word = encode(mnemonic, operands)
                except (KeyError, ValueError, SyntaxError) as error:
                    raise ValueError(f"{mnemonic} {operands}: {error}") from error
                if word is not None:
                    if extension == "rvo":
                        statement = f"{label}.8byte {word:#018x}"
                    else:
                        statement = f"{label}.4byte {word:#010x}"
                    replacements += 1
            statements.append(statement)
        output.append(";".join(statements))
    if replacements == 0:
        raise ValueError(f"No {extension} instruction was encoded")
    return "\n".join(output) + "\n"


def main():
    catalogue_path, extension, driver, *arguments = sys.argv[1:]
    compiler = shlex.split(driver)
    sys.dont_write_bytecode = True
    sys.path.insert(0, str(Path(catalogue_path).resolve() / "src"))
    from riscv_opcodes.constants import arg_lut
    from riscv_opcodes.shared_utils import create_inst_dict

    march = next(option for option in arguments if option.startswith("-march=rv"))
    xlen = int(march[len("-march=rv"):][:2])
    source_index = max(index for index, name in enumerate(arguments) if name.endswith(".S"))
    source = arguments[source_index]
    flags = [option for option in arguments if option.startswith(("-I", "-D", "-m"))]
    preprocessed = subprocess.check_output(
        [*compiler, *flags, "-E", "-P", "-x", "assembler-with-cpp", source], text=True,
    )
    if extension == "p":
        encoder = packed_encoder(create_inst_dict(["unratified/rv*_p"], True), arg_lut, xlen)
    elif extension == "zalasr":
        encoder = zalasr_encoder(create_inst_dict(["rv_zalasr"], False))
    elif extension == "rvo":
        encoder = rvo_encoder(create_inst_dict(["unratified/rv_o"], False), arg_lut)
    else:
        raise ValueError(f"Unsupported extension: {extension}")
    with tempfile.TemporaryDirectory() as directory:
        assembly = Path(directory) / "test.s"
        assembly.write_text(rewrite(preprocessed, extension, encoder), encoding="utf-8")
        arguments[source_index] = str(assembly)
        subprocess.run([*compiler, *arguments], check=True)


if __name__ == "__main__":
    main()
