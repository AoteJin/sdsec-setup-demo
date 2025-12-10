OUTPUT_ARCH( "riscv" )
ENTRY(_start)

SECTIONS
{
  . = 0x80000000;
  .text.init : { *(.text.init) }
  . = ALIGN(0x1000);
  .tohost : { *(.tohost) }
  . = ALIGN(0x1000);
  .text : { *(.text) }
  . = ALIGN(0x1000);
  .data : { *(.data) }
  .bss : { *(.bss) }
  .stack : {
   . = ALIGN(16);
  _stack_end = .;
  . += 0x2000;
  . = ALIGN(16);
  _stack = .;
  __stack = _stack;
  FILL(0xff);
   . = ALIGN(16);
  }
  _end = .;
}

