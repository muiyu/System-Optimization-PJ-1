edge8.off:     file format elf64-x86-64


Disassembly of section .init:

Disassembly of section .plt:

Disassembly of section .bolt.org.text:

Disassembly of section .fini:

Disassembly of section .text:

000000000080040c <kernel>:
  80040c:	48 89 f8             	mov    %rdi,%rax
  80040f:	41 b8 45 23 01 00    	mov    $0x12345,%r8d
  800415:	48 6b c0 80          	imul   $0xffffffffffffff80,%rax,%rax
  800419:	48 6b c0 01          	imul   $0x1,%rax,%rax
  80041d:	48 85 c0             	test   %rax,%rax
  800420:	0f 94 c2             	sete   %dl
  800423:	0f b6 d2             	movzbl %dl,%edx
  800426:	48 01 d0             	add    %rdx,%rax
  800429:	48 ff ce             	dec    %rsi
  80042c:	75 e7                	jne    800415 <kernel+0x9>
  80042e:	c3                   	ret
