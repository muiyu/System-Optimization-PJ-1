live_of.off:     file format elf64-x86-64


Disassembly of section .init:

Disassembly of section .plt:

Disassembly of section .bolt.org.text:

Disassembly of section .fini:

Disassembly of section .text:

000000000080040c <kernel>:
  80040c:	48 89 f8             	mov    %rdi,%rax
  80040f:	41 b8 45 23 01 00    	mov    $0x12345,%r8d
  800415:	48 6b c0 f9          	imul   $0xfffffffffffffff9,%rax,%rax
  800419:	48 6b c0 0d          	imul   $0xd,%rax,%rax
  80041d:	0f 90 c2             	seto   %dl
  800420:	0f b6 d2             	movzbl %dl,%edx
  800423:	48 01 d0             	add    %rdx,%rax
  800426:	48 ff ce             	dec    %rsi
  800429:	75 ea                	jne    800415 <kernel+0x9>
  80042b:	c3                   	ret
