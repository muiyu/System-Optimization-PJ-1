alias64.off:     file format elf64-x86-64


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
  800425:	48 89 c1             	mov    %rax,%rcx
  800428:	83 f9 07             	cmp    $0x7,%ecx
  80042b:	75 09                	jne    800436 <kernel+0x2a>
  80042d:	4c 01 c0             	add    %r8,%rax
  800430:	48 ff ce             	dec    %rsi
  800433:	75 e0                	jne    800415 <kernel+0x9>
  800435:	c3                   	ret    
  800436:	4c 29 c0             	sub    %r8,%rax
  800439:	eb f5                	jmp    800430 <kernel+0x24>
