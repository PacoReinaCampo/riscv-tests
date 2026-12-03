#=======================================================================
# Makefile for riscv-tests/isa
#-----------------------------------------------------------------------

XLEN ?= 64

src_dir := .

ifeq ($(XLEN),64)
include $(src_dir)/rv64ui/Makefrag
include $(src_dir)/rv64uc/Makefrag
include $(src_dir)/rv64um/Makefrag
include $(src_dir)/rv64ua/Makefrag
include $(src_dir)/rv64uf/Makefrag
include $(src_dir)/rv64ud/Makefrag
include $(src_dir)/rv64up/Makefrag
include $(src_dir)/rv64uzabha/Makefrag
include $(src_dir)/rv64uzabha_zacas/Makefrag
include $(src_dir)/rv64uzacas/Makefrag
include $(src_dir)/rv64uzalasr/Makefrag
include $(src_dir)/rv64uziccid/Makefrag
include $(src_dir)/rv64uzfh/Makefrag
include $(src_dir)/rv64uzba/Makefrag
include $(src_dir)/rv64uzbb/Makefrag
include $(src_dir)/rv64uzbc/Makefrag
include $(src_dir)/rv64uzbkb/Makefrag
include $(src_dir)/rv64uzbkx/Makefrag
include $(src_dir)/rv64uzbs/Makefrag
include $(src_dir)/rv64uzicond/Makefrag
include $(src_dir)/rv64si/Makefrag
include $(src_dir)/rv64ssvnapot/Makefrag
include $(src_dir)/rv64mi/Makefrag
include $(src_dir)/rv64mzicbo/Makefrag
include $(src_dir)/hypervisor/Makefrag
include $(src_dir)/hypervisor-svadu/Makefrag
include $(src_dir)/hypervisor-zicclsm/Makefrag
else
include $(src_dir)/rv32ui/Makefrag
include $(src_dir)/rv32uc/Makefrag
include $(src_dir)/rv32um/Makefrag
include $(src_dir)/rv32ua/Makefrag
include $(src_dir)/rv32uf/Makefrag
include $(src_dir)/rv32ud/Makefrag
include $(src_dir)/rv32up/Makefrag
include $(src_dir)/rv32uzabha/Makefrag
include $(src_dir)/rv32uzabha_zacas/Makefrag
include $(src_dir)/rv32uzacas/Makefrag
include $(src_dir)/rv32uzalasr/Makefrag
include $(src_dir)/rv32uzfh/Makefrag
include $(src_dir)/rv32uzba/Makefrag
include $(src_dir)/rv32uzbb/Makefrag
include $(src_dir)/rv32uzbc/Makefrag
include $(src_dir)/rv32uzbkb/Makefrag
include $(src_dir)/rv32uzbkx/Makefrag
include $(src_dir)/rv32uzbs/Makefrag
include $(src_dir)/rv32uzicond/Makefrag
include $(src_dir)/rv32si/Makefrag
include $(src_dir)/rv32mi/Makefrag
endif

default: all

#--------------------------------------------------------------------
# Build rules
#--------------------------------------------------------------------

RISCV_PREFIX ?= riscv$(XLEN)-unknown-elf-
ifeq ($(shell which $(RISCV_PREFIX)gcc 2> /dev/null),)
	ALT_XLEN := $(if $(call eq,$(XLEN),64),32,64)
  RISCV_PREFIX := riscv$(ALT_XLEN)-unknown-elf-
  ifeq ($(shell which $(RISCV_PREFIX)gcc 2> /dev/null),)
    $(error couldn't find gcc)
  endif
endif

RISCV_PREFIX ?= riscv$(XLEN)-unknown-elf-
RISCV_GCC ?= $(RISCV_PREFIX)gcc
RISCV_GCC_OPTS ?= -static -mcmodel=medany -fvisibility=hidden -nostdlib -nostartfiles
RISCV_OBJDUMP ?= $(RISCV_PREFIX)objdump --disassemble-all --disassemble-zeroes --section=.text --section=.text.startup --section=.text.init --section=.data
RISCV_NM ?= $(RISCV_PREFIX)nm
RISCV_SIM ?= spike
RISCV_OPCODES ?=
PYTHON ?= python3
REQUIRE_ALL_ISA_TESTS ?= 0

.DELETE_ON_ERROR:

vpath %.S $(src_dir)

spike_extensions = ziccid_zfh_zicboz_svnapot_zicntr_zba_zbb_zbkb_zbkx_zbc_zbs_zicond_zicclsm_zacas_zabha_zalasr
spike_base = $(if $(filter 64,$(XLEN)),rv64gch,rv32gc)
spike_isa = $(spike_base)_$(spike_extensions)

#------------------------------------------------------------
# Build assembly tests

%.dump: %
	$(RISCV_OBJDUMP) $< > $@

%.out: %
	$(RISCV_SIM) --isa=$(spike_isa) $< > $@ 2>&1 || { cat $@; exit 1; }

%.out32: %
	$(RISCV_SIM) --isa=$(spike_isa) $< > $@ 2>&1 || { cat $@; exit 1; }

define compile_template

$(1)_native := $$(shell $$(RISCV_GCC) $(2) -c -x c /dev/null -o /dev/null >/dev/null 2>&1 && printf yes)
$(1)_fallback := $$(and $(4),$$(RISCV_OPCODES))
$(1)_flags = $$(if $$($(1)_native),$(2),$(4))
$(1)_driver = $$(if $$(and $$($(1)_fallback),$$(if $$($(1)_native),,yes)),$$(PYTHON) "$(src_dir)/encode-extension.py" "$$(RISCV_OPCODES)" $(5) "$$(RISCV_GCC)",$$(RISCV_GCC))

$$($(1)_p_tests): $(1)-p-%: $(1)/%.S $$($(1)_p_deps)
	$$($(1)_driver) $$($(1)_flags) $$(RISCV_GCC_OPTS) -I$(src_dir)/../env/p -I$(src_dir)/macros/scalar -T$(src_dir)/../env/p/link.ld $$< -o $$@
$(1)_tests += $$($(1)_p_tests)

$$($(1)_v_tests): $(1)-v-%: $(1)/%.S
	$$($(1)_driver) $$($(1)_flags) $$(RISCV_GCC_OPTS) -DENTROPY=0x$$(shell echo \$$@ | md5sum | cut -c 1-7) -std=gnu99 -O2 -I$(src_dir)/../env/v -I$(src_dir)/macros/scalar -T$(src_dir)/../env/v/link.ld $(src_dir)/../env/v/entry.S $(src_dir)/../env/v/*.c $$< -o $$@
$(1)_tests += $$($(1)_v_tests)

$(1)_tests_dump = $$(addsuffix .dump, $$($(1)_tests))

$(1): $$($(1)_tests_dump)

.PHONY: $(1)

ifneq ($$(strip $$($(1)_native)$$($(1)_fallback)),)
$(or $(3),tests) += $$($(1)_tests)
else
omitted_tests += $$($(1)_tests)
endif

endef

ifeq ($(XLEN),64)
$(eval $(call compile_template,rv64ui,-march=rv64g -mabi=lp64d))
$(eval $(call compile_template,rv64uc,-march=rv64g -mabi=lp64d))
$(eval $(call compile_template,rv64um,-march=rv64g -mabi=lp64d))
$(eval $(call compile_template,rv64ua,-march=rv64g -mabi=lp64d))
$(eval $(call compile_template,rv64uf,-march=rv64g -mabi=lp64d))
$(eval $(call compile_template,rv64ud,-march=rv64g -mabi=lp64d))
$(eval $(call compile_template,rv64up,-march=rv64gp -mabi=lp64,,-march=rv64gc -mabi=lp64,p))
$(eval $(call compile_template,rv64uzabha,-march=rv64g_zabha -mabi=lp64d))
$(eval $(call compile_template,rv64uzabha_zacas,-march=rv64g_zacas_zabha -mabi=lp64d))
$(eval $(call compile_template,rv64uzacas,-march=rv64g_zacas -mabi=lp64d))
$(eval $(call compile_template,rv64uzalasr,-march=rv64g_zalasr -mabi=lp64d,,-march=rv64g -mabi=lp64d,zalasr))
$(eval $(call compile_template,rv64uziccid,-march=rv64g -mabi=lp64d))
$(eval $(call compile_template,rv64uzfh,-march=rv64g_zfh -mabi=lp64d))
$(eval $(call compile_template,rv64uzba,-march=rv64g_zba -mabi=lp64d))
$(eval $(call compile_template,rv64uzbb,-march=rv64g_zbb -mabi=lp64d))
$(eval $(call compile_template,rv64uzbc,-march=rv64g_zbc -mabi=lp64d))
$(eval $(call compile_template,rv64uzbkb,-march=rv64g_zbkb -mabi=lp64))
$(eval $(call compile_template,rv64uzbkx,-march=rv64g_zbkx -mabi=lp64))
$(eval $(call compile_template,rv64uzbs,-march=rv64g_zbs -mabi=lp64d))
$(eval $(call compile_template,rv64uzicond,-march=rv64g_zicond -mabi=lp64))
$(eval $(call compile_template,rv64mzicbo,-march=rv64g_zicboz -mabi=lp64d))
$(eval $(call compile_template,rv64si,-march=rv64g -mabi=lp64d))
$(eval $(call compile_template,rv64ssvnapot,-march=rv64g -mabi=lp64d))
$(eval $(call compile_template,rv64mi,-march=rv64g -mabi=lp64d))
$(eval $(call compile_template,hypervisor,-march=rv64gh -mabi=lp64d))
$(eval $(call compile_template,hypervisor-svadu,-march=rv64gh -mabi=lp64d))
$(eval $(call compile_template,hypervisor-zicclsm,-march=rv64gh -mabi=lp64d))
else
$(eval $(call compile_template,rv32ui,-march=rv32g -mabi=ilp32))
$(eval $(call compile_template,rv32uc,-march=rv32g -mabi=ilp32))
$(eval $(call compile_template,rv32um,-march=rv32g -mabi=ilp32))
$(eval $(call compile_template,rv32ua,-march=rv32g -mabi=ilp32))
$(eval $(call compile_template,rv32uf,-march=rv32g -mabi=ilp32))
$(eval $(call compile_template,rv32ud,-march=rv32g -mabi=ilp32))
$(eval $(call compile_template,rv32up,-march=rv32gp -mabi=ilp32,,-march=rv32gc -mabi=ilp32,p))
$(eval $(call compile_template,rv32uzabha,-march=rv32g_zabha -mabi=ilp32))
$(eval $(call compile_template,rv32uzabha_zacas,-march=rv32g_zacas_zabha -mabi=ilp32))
$(eval $(call compile_template,rv32uzacas,-march=rv32g_zacas -mabi=ilp32))
$(eval $(call compile_template,rv32uzalasr,-march=rv32g_zalasr -mabi=ilp32,,-march=rv32g -mabi=ilp32,zalasr))
$(eval $(call compile_template,rv32uzfh,-march=rv32g_zfh -mabi=ilp32))
$(eval $(call compile_template,rv32uzba,-march=rv32g_zba -mabi=ilp32))
$(eval $(call compile_template,rv32uzbb,-march=rv32g_zbb -mabi=ilp32))
$(eval $(call compile_template,rv32uzbc,-march=rv32g_zbc -mabi=ilp32))
$(eval $(call compile_template,rv32uzbkb,-march=rv32g_zbkb -mabi=ilp32))
$(eval $(call compile_template,rv32uzbkx,-march=rv32g_zbkx -mabi=ilp32))
$(eval $(call compile_template,rv32uzbs,-march=rv32g_zbs -mabi=ilp32))
$(eval $(call compile_template,rv32uzicond,-march=rv32g_zicond -mabi=ilp32))
$(eval $(call compile_template,rv32si,-march=rv32g -mabi=ilp32))
$(eval $(call compile_template,rv32mi,-march=rv32g -mabi=ilp32))
endif

extra_abi = $(if $(filter 64,$(XLEN)),lp64d,ilp32d)
extra_arch = -march=rv$(XLEN)gc -mabi=$(extra_abi)
extra_suites = me uzabhlrsc uzibi uzilx uq uv uxw uxy uzbp uzknh uzvkned uxwk uxyk uxn uxt uxu mxx mo
include $(addprefix $(src_dir)/rv$(XLEN),$(addsuffix /Makefrag,$(extra_suites)))

$(foreach suite,$(extra_suites),$(eval $(call compile_template,rv$(XLEN)$(suite),$(extra_arch),extra_tests)))

extra_packed_test = rv$(XLEN)up-p-padd_b_no_carry
extra_tests += $(extra_packed_test)
$(extra_packed_test): private rv$(XLEN)up_driver = $(RISCV_GCC)
$(extra_packed_test): private rv$(XLEN)up_flags = $(extra_arch)
ifeq ($(XLEN),32)
$(extra_packed_test): $(src_dir)/rv64up/padd_b_no_carry.S
endif

define spike_run_options
$(addprefix run-,$(rv$(XLEN)$(1)_p_tests)): private spike_extra_isa := rv$(XLEN)$(2)
$(addprefix run-,$(rv$(XLEN)$(1)_p_tests)): private spike_extra_priv := $(or $(3),msu)
endef

$(eval $(call spike_run_options,me,e,m))
$(eval $(call spike_run_options,uzabhlrsc,gc_zabhlrsc))
$(eval $(call spike_run_options,uzibi,gc_zibi))
$(eval $(call spike_run_options,uzilx,gc_zilx))
$(eval $(call spike_run_options,uq,gqc))
$(eval $(call spike_run_options,uv,gcv))
$(eval $(call spike_run_options,uxw,gc_xw))
$(eval $(call spike_run_options,uxy,gc_xy))
$(eval $(call spike_run_options,uzbp,gcb_zbp))
$(eval $(call spike_run_options,uzknh,gc_zknh))
$(eval $(call spike_run_options,uzvkned,gcv_zvkned))
$(eval $(call spike_run_options,uxwk,gc_xwk))
$(eval $(call spike_run_options,uxyk,gc_xyk))
$(eval $(call spike_run_options,uxn,gc_xn,mu))
$(eval $(call spike_run_options,uxt,gc_xt))
$(eval $(call spike_run_options,uxu,gc_xu,mu))
$(eval $(call spike_run_options,mxx,gc_xx))
$(eval $(call spike_run_options,mo,gc_rvo))

run-rv$(XLEN)uzabhlrsc-p-lrsc_disabled: private spike_extra_isa := rv$(XLEN)gc_zabha
run-$(extra_packed_test): private spike_extra_isa := rv$(XLEN)gcp
run-$(extra_packed_test): private spike_extra_priv := msu

rvo_add = rv$(XLEN)ui-p-add-o
$(rvo_add): $(src_dir)/rv$(XLEN)ui/add.S $(src_dir)/rv64ui/add.S $(src_dir)/encode-extension.py $(RISCV_OPCODES)/extensions/unratified/rv_o
	$(PYTHON) "$(src_dir)/encode-extension.py" "$(RISCV_OPCODES)" rvo "$(RISCV_GCC)" $(extra_arch) $(RISCV_GCC_OPTS) -DRVTEST_RVO -I$(src_dir)/../env/p -I$(src_dir)/macros/scalar -T$(src_dir)/../env/p/link.ld $< -o $@

.PHONY: run-rvo run-$(rvo_add)
run-rvo: run-$(rvo_add) $(addprefix run-,$(rv$(XLEN)mo_p_tests))

run-$(rvo_add): $(rvo_add)
	$(RISCV_SIM) --isa=rv$(XLEN)gc_rvo $<

ifneq ($(strip $(RISCV_OPCODES)),)
isa-extra: $(rvo_add)
run-isa-extra: run-$(rvo_add)
endif

junk += $(rvo_add)

extra_runs := $(addprefix run-,$(extra_tests))
$(extra_runs): run-%: %
	$(RISCV_SIM) --isa=$(spike_extra_isa) --priv=$(spike_extra_priv) $<

.PHONY: isa-extra run-isa-extra $(extra_runs)
isa-extra: $(extra_tests)
run-isa-extra: $(extra_runs)

junk += $(extra_tests) $(addsuffix .dump,$(extra_tests))

tests_dump = $(addsuffix .dump,$(tests))
tests_hex = $(addsuffix .hex,$(tests))
run_suffix = $(if $(filter 64,$(XLEN)),.out,.out32)
tests_out = $(addsuffix $(run_suffix),$(filter-out $(extra_packed_test),$(tests)))
packed_tests_out = $(filter rv$(XLEN)up-%,$(tests_out))
svadu_tests_out = $(filter hypervisor-svadu-%,$(tests_out))

$(packed_tests_out): private spike_isa = $(if $(filter 64,$(XLEN)),rv64gcph,rv32gcp)_$(spike_extensions)
$(svadu_tests_out): private spike_isa = $(spike_base)_$(spike_extensions)_svadu

.PHONY: coverage run
coverage:
	@printf '%s\n' 'ISA RV$(XLEN) ordinary: $(words $(tests_out))' 'ISA RV$(XLEN) extra: $(words $(extra_tests))' 'ISA RV$(XLEN) omitted: $(words $(omitted_tests))'
	@$(if $(omitted_tests),$(foreach test,$(omitted_tests),printf '%s\n' 'OMITTED $(test)';),:)
	@test "$(REQUIRE_ALL_ISA_TESTS)" != 1 || test -z "$(strip $(omitted_tests))"

run: coverage $(tests_out)

SAIL_SIM ?= sail_riscv_sim
SAIL_CONFIG ?=
SAIL_P_CONFIG ?=
sail_isa = $(shell $(SAIL_SIM) --config "$(SAIL_CONFIG)" --enable-experimental-extensions --print-isa-string 2>/dev/null)
ifneq ($(filter run-sail-common run-sail-%,$(MAKECMDGOALS)),)
sail_arch := $(filter rv$(XLEN)%,$(sail_isa))
ifeq ($(sail_arch),)
$(error Could not read the RV$(XLEN) ISA from $(SAIL_SIM) using $(SAIL_CONFIG))
endif
sail_letters := $(firstword $(subst _, ,$(sail_arch)))
sail_unavailable := $(if $(and $(findstring p,$(sail_letters)),$(SAIL_P_CONFIG)),,rv$(XLEN)up-%) $(if $(findstring _zalasr,$(sail_arch)),,rv$(XLEN)uzalasr-%)
sail_tests := $(filter-out $(sail_unavailable) $(extra_packed_test),$(tests))
sail_runs := $(addprefix run-sail-,$(sail_tests))
sail_omitted := $(filter-out $(sail_tests) $(extra_packed_test),$(tests))

.PHONY: run-sail-common $(sail_runs)
run-sail-common: $(sail_runs)
	@$(if $(sail_omitted),$(foreach test,$(sail_omitted),printf '%s\n' 'SAIL OMITTED $(test)';),:)
	@printf '%s\n' 'Sail RV$(XLEN) shared: $(words $(sail_tests))' 'Sail RV$(XLEN) outside shared suite: $(words $(sail_omitted))'

sail_packed_runs := $(filter run-sail-rv$(XLEN)up-%,$(sail_runs))
sail_svadu_runs := $(filter run-sail-hypervisor-svadu-%,$(sail_runs))
$(sail_packed_runs): private spike_isa = $(if $(filter 64,$(XLEN)),rv64gcph,rv32gcp)_$(spike_extensions)
$(sail_packed_runs): private sail_override = --config-override "$(SAIL_P_CONFIG)"
$(sail_svadu_runs): private spike_isa = $(spike_base)_$(spike_extensions)_svadu

$(sail_runs): run-sail-%: %
	@set -e; \
	  symbols=$$($(RISCV_NM) --defined-only "$<"); \
	  bounds=$$(printf '%s\n' "$$symbols" | awk '$$3 == "begin_signature" { first = $$1 } $$3 == "end_signature" { last = $$1 } END { if (first != "" && last != "") print first, last }'); \
	  set -- $$bounds; \
	  if test "$$#" = 2 && test "$$((0x$$1))" -lt "$$((0x$$2))"; then \
	    signatures=$$(mktemp -d); \
	    trap 'rm -f "$$signatures/spike" "$$signatures/sail"; rmdir "$$signatures"' EXIT; \
	    $(RISCV_SIM) --isa=$(spike_isa) "+signature=$$signatures/spike" +signature-granularity=4 "$<"; \
	    set -- --signature-granularity 4 --test-signature "$$signatures/sail"; \
	  else \
	    signatures=; \
	    set --; \
	  fi; \
	  output=$$($(SAIL_SIM) --config "$(SAIL_CONFIG)" $(sail_override) --enable-experimental-extensions --inst-limit 250000 "$$@" "$<" 2>&1) && \
	    printf '%s\n' "$$output" | grep -qx SUCCESS || { printf '%s\n' "$$output"; exit 1; }; \
	  if test -n "$$signatures"; then \
	    diff -u "$$signatures/spike" "$$signatures/sail"; \
	    printf '%s\n' 'SIGNATURE $<'; \
	  fi; \
	  printf '%s\n' 'PASS $<'

endif

junk += $(tests) $(tests_dump) $(tests_hex) $(tests_out)

#------------------------------------------------------------
# Default

all: $(tests_dump)

#------------------------------------------------------------
# Counter-instrumented ISA tests
#------------------------------------------------------------

ifeq ($(XLEN),64)
define counter_test_template
counter_tests += $(1)-p-$(2)_counters
$(1)-p-$(2)_counters: $(src_dir)/$(or $(5),$(1))/$(2).S $(src_dir)/../env/p/link.ld
	$$(RISCV_GCC) -march=$(or $(3),rv64gc) -mabi=lp64d -DRISCV_TEST_MICRO $(4) $$(RISCV_GCC_OPTS) -I$(src_dir)/../env/p -I$(src_dir)/macros/scalar -T$(src_dir)/../env/p/link.ld -MMD -MP -MF $$@.d $$< -o $$@
endef

$(eval $(call counter_test_template,rv64uv,segment))
$(eval $(call counter_test_template,rv64uxw,segment))
$(eval $(call counter_test_template,rv64uxy,segment))
$(eval $(call counter_test_template,rv64ud,fadd))
$(eval $(call counter_test_template,rv64uf,fadd))
$(eval $(call counter_test_template,rv64uq,fadd))
$(eval $(call counter_test_template,rv64uzbb,clz,rv64gc_zbb))
$(eval $(call counter_test_template,rv64uxn,uret))
$(eval $(call counter_test_template,rv64up,padd_b_no_carry))
$(eval $(call counter_test_template,rv64mxt,transaction,rv64g,-DMICRO_TEST_OPERATIONS=2 -DTRANSACTION_TVM=RVTEST_RV64M,rv64uxt))
$(eval $(call counter_test_template,hypervisor,2-stage_translation,rv64gch,-DMICRO_TEST_OPERATIONS=2 -DMICRO_TEST_EXPLICIT_END))
$(eval $(call counter_test_template,rv64si,scall))
$(eval $(call counter_test_template,rv64uxu,utrapret))
$(eval $(call counter_test_template,rv64mxx,mtrapret,,-DMICRO_TEST_EXPLICIT_END))
$(eval $(call counter_test_template,rv64uzvkned,vaesz))
$(eval $(call counter_test_template,rv64uxwk,vaesz))
$(eval $(call counter_test_template,rv64uzkne,aes64es,rv64gc_zkne))
$(eval $(call counter_test_template,rv64uxyk,vaesz))

counter_tests_dump = $(addsuffix .dump,$(counter_tests))
counter_tests_dep = $(addsuffix .d,$(counter_tests))

all: $(counter_tests_dump)
junk += $(counter_tests) $(counter_tests_dump) $(counter_tests_dep)

-include $(counter_tests_dep)
endif

#------------------------------------------------------------
# Clean up

clean:
	rm -rf $(junk)
