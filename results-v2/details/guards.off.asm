guards.off:     file format elf64-x86-64


Disassembly of section .init:

Disassembly of section .plt:

Disassembly of section .bolt.org.text:

Disassembly of section .fini:

Disassembly of section .text:

00000000008003cc <kernel>:
  8003cc:	48 89 f8             	mov    %rdi,%rax
  8003cf:	41 b8 45 23 01 00    	mov    $0x12345,%r8d
  8003d5:	a8 01                	test   $0x1,%al
  8003d7:	74 07                	je     8003e0 <kernel+0x14>
  8003d9:	b9 07 00 00 00       	mov    $0x7,%ecx
  8003de:	eb 05                	jmp    8003e5 <kernel+0x19>
  8003e0:	b9 07 00 00 00       	mov    $0x7,%ecx
  8003e5:	83 f9 07             	cmp    $0x7,%ecx
  8003e8:	75 2c                	jne    800416 <kernel+0x4a>
  8003ea:	83 f9 07             	cmp    $0x7,%ecx
  8003ed:	75 27                	jne    800416 <kernel+0x4a>
  8003ef:	83 f9 07             	cmp    $0x7,%ecx
  8003f2:	75 22                	jne    800416 <kernel+0x4a>
  8003f4:	83 f9 07             	cmp    $0x7,%ecx
  8003f7:	75 1d                	jne    800416 <kernel+0x4a>
  8003f9:	83 f9 07             	cmp    $0x7,%ecx
  8003fc:	75 18                	jne    800416 <kernel+0x4a>
  8003fe:	83 f9 07             	cmp    $0x7,%ecx
  800401:	75 13                	jne    800416 <kernel+0x4a>
  800403:	83 f9 07             	cmp    $0x7,%ecx
  800406:	75 0e                	jne    800416 <kernel+0x4a>
  800408:	83 f9 07             	cmp    $0x7,%ecx
  80040b:	75 09                	jne    800416 <kernel+0x4a>
  80040d:	4c 01 c0             	add    %r8,%rax
  800410:	48 ff ce             	dec    %rsi
  800413:	75 c0                	jne    8003d5 <kernel+0x9>
  800415:	c3                   	ret    
  800416:	4c 29 c0             	sub    %r8,%rax
  800419:	eb f5                	jmp    800410 <kernel+0x44>
