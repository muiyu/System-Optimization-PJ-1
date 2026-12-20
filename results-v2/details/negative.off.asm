negative.off:     file format elf64-x86-64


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
  8003e5:	ba fd ff ff ff       	mov    $0xfffffffd,%edx
  8003ea:	83 fa fd             	cmp    $0xfffffffd,%edx
  8003ed:	75 09                	jne    8003f8 <kernel+0x2c>
  8003ef:	4c 01 c0             	add    %r8,%rax
  8003f2:	48 ff ce             	dec    %rsi
  8003f5:	75 de                	jne    8003d5 <kernel+0x9>
  8003f7:	c3                   	ret    
  8003f8:	4c 29 c0             	sub    %r8,%rax
  8003fb:	eb f5                	jmp    8003f2 <kernel+0x26>
