zero_test.off:     file format elf64-x86-64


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
  8003e5:	31 d2                	xor    %edx,%edx
  8003e7:	85 d2                	test   %edx,%edx
  8003e9:	75 09                	jne    8003f4 <kernel+0x28>
  8003eb:	4c 01 c0             	add    %r8,%rax
  8003ee:	48 ff ce             	dec    %rsi
  8003f1:	75 e2                	jne    8003d5 <kernel+0x9>
  8003f3:	c3                   	ret    
  8003f4:	4c 29 c0             	sub    %r8,%rax
  8003f7:	eb f5                	jmp    8003ee <kernel+0x22>
