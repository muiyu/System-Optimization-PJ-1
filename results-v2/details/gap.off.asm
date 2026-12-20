gap.off:     file format elf64-x86-64


Disassembly of section .init:

Disassembly of section .plt:

Disassembly of section .bolt.org.text:

Disassembly of section .fini:

Disassembly of section .text:

00000000008003cc <kernel>:
  8003cc:	48 89 f8             	mov    %rdi,%rax
  8003cf:	41 b8 45 23 01 00    	mov    $0x12345,%r8d
  8003d5:	48 6b c0 03          	imul   $0x3,%rax,%rax
  8003d9:	4c 31 c0             	xor    %r8,%rax
  8003dc:	48 6b c0 05          	imul   $0x5,%rax,%rax
  8003e0:	4c 01 c0             	add    %r8,%rax
  8003e3:	48 ff ce             	dec    %rsi
  8003e6:	75 ed                	jne    8003d5 <kernel+0x9>
  8003e8:	c3                   	ret
