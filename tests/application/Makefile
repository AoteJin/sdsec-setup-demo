RISCV_TOOL ?= $(RISCV)
RISCV_PREFIX ?= riscv64-unknown-elf-

RISCV_GCC := $(RISCV_TOOL)/bin/$(RISCV_PREFIX)gcc
RISCV_OBJDUMP := $(RISCV_TOOL)/bin/$(RISCV_PREFIX)objdump

SRC += abc.c

GCC_OPT := -T link.ld -g -O0 -nostartfiles -nostdlib -march=rv64g_zifencei

ELF := a.out
PK_ELF := a.pk.out

.PHONY:  all pk_elf clean

all: $(ELF)

pk_elf: $(PK_ELF)

$(ELF) : $(SRC)
	$(RISCV_GCC) crt.S $(SRC) $(GCC_OPT) -o $(ELF) 
	$(RISCV_OBJDUMP) -D -x $@ > $(subst .out,.objdump, $(ELF))

$(PK_ELF) : $(SRC)
	$(RISCV_GCC) $(SRC) -g -O0 -o $(PK_ELF) 
	$(RISCV_OBJDUMP) -D -x $@ > $(subst .out,.objdump, $(PK_ELF))

clean:
	rm $(patsubst %.out,%, $(ELF)).*
	rm $(patsubst %.out,%, $(PK_ELF)).*
	rm build.log
