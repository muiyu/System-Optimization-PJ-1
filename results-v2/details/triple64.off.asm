triple64.off:     file format elf64-x86-64


Disassembly of section .init:

Disassembly of section .plt:

Disassembly of section .bolt.org.text:

Disassembly of section .fini:

Disassembly of section .text:

00000000008003cc <kernel>:
  8003cc:	48 89 f8             	mov    %rdi,%rax
  8003cf:	41 b8 45 23 01 00    	mov    $0x12345,%r8d
  8003d5:	48 6b c0 0b          	imul   $0xb,%rax,%rax
  8003d9:	48 6b c0 11          	imul   $0x11,%rax,%rax
  8003dd:	48 6b c0 13          	imul   $0x13,%rax,%rax
  8003e1:	4c 01 c0             	add    %r8,%rax
  8003e4:	48 ff ce             	dec    %rsi
  8003e7:	75 ec                	jne    8003d5 <kernel+0x9>
  8003e9:	c3                   	ret
