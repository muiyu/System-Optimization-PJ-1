wrap32.off:     file format elf64-x86-64


Disassembly of section .init:

Disassembly of section .plt:

Disassembly of section .bolt.org.text:

Disassembly of section .fini:

Disassembly of section .text:

00000000008003cc <kernel>:
  8003cc:	48 89 f8             	mov    %rdi,%rax
  8003cf:	41 b8 45 23 01 00    	mov    $0x12345,%r8d
  8003d5:	69 c0 01 00 01 00    	imul   $0x10001,%eax,%eax
  8003db:	69 c0 03 00 01 00    	imul   $0x10003,%eax,%eax
  8003e1:	44 31 c0             	xor    %r8d,%eax
  8003e4:	48 ff ce             	dec    %rsi
  8003e7:	75 ec                	jne    8003d5 <kernel+0x9>
  8003e9:	c3                   	ret
