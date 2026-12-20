pair64.on:     file format elf64-x86-64


Disassembly of section .init:

Disassembly of section .plt:

Disassembly of section .bolt.org.text:

Disassembly of section .fini:

Disassembly of section .text:

00000000008003cc <kernel>:
  8003cc:	48 89 f8             	mov    %rdi,%rax
  8003cf:	41 b8 45 23 01 00    	mov    $0x12345,%r8d
  8003d5:	48 6b d0 a5          	imul   $0xffffffffffffffa5,%rax,%rdx
  8003d9:	4c 01 c2             	add    %r8,%rdx
  8003dc:	48 89 d0             	mov    %rdx,%rax
  8003df:	48 ff ce             	dec    %rsi
  8003e2:	75 f1                	jne    8003d5 <kernel+0x9>
  8003e4:	c3                   	ret
