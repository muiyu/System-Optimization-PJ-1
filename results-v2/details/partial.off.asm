partial.off:     file format elf64-x86-64


Disassembly of section .init:

Disassembly of section .plt:

Disassembly of section .bolt.org.text:

Disassembly of section .fini:

Disassembly of section .text:

000000000080040c <kernel>:
  80040c:	48 89 f8             	mov    %rdi,%rax
  80040f:	41 b8 45 23 01 00    	mov    $0x12345,%r8d
  800415:	a8 01                	test   $0x1,%al
  800417:	74 07                	je     800420 <kernel+0x14>
  800419:	b9 07 00 00 00       	mov    $0x7,%ecx
  80041e:	eb 05                	jmp    800425 <kernel+0x19>
  800420:	b9 07 00 00 00       	mov    $0x7,%ecx
  800425:	88 c1                	mov    %al,%cl
  800427:	83 f9 07             	cmp    $0x7,%ecx
  80042a:	75 09                	jne    800435 <kernel+0x29>
  80042c:	4c 01 c0             	add    %r8,%rax
  80042f:	48 ff ce             	dec    %rsi
  800432:	75 e1                	jne    800415 <kernel+0x9>
  800434:	c3                   	ret    
  800435:	4c 29 c0             	sub    %r8,%rax
  800438:	eb f5                	jmp    80042f <kernel+0x23>
