wide64.off:     file format elf64-x86-64


Disassembly of section .init:

Disassembly of section .plt:

Disassembly of section .bolt.org.text:

Disassembly of section .fini:

Disassembly of section .text:

000000000080040c <kernel>:
  80040c:	48 89 f8             	mov    %rdi,%rax
  80040f:	41 b8 45 23 01 00    	mov    $0x12345,%r8d
  800415:	48 69 c0 01 00 01 00 	imul   $0x10001,%rax,%rax
  80041c:	48 69 c0 03 00 01 00 	imul   $0x10003,%rax,%rax
  800423:	4c 31 c0             	xor    %r8,%rax
  800426:	48 ff ce             	dec    %rsi
  800429:	75 ea                	jne    800415 <kernel+0x9>
  80042b:	c3                   	ret
