hash_staged.off:     file format elf64-x86-64


Disassembly of section .init:

Disassembly of section .plt:

Disassembly of section .plt.sec:

Disassembly of section .bolt.org.text:

Disassembly of section .fini:

Disassembly of section .text:

000000000080034c <kernel>:
  80034c:	f3 0f 1e fa          	endbr64 
  800350:	48 89 f8             	mov    %rdi,%rax
  800353:	48 85 f6             	test   %rsi,%rsi
  800356:	74 38                	je     800390 <kernel+0x44>
  800358:	31 d2                	xor    %edx,%edx
  80035a:	48 8d 3d 1f 3d c0 ff 	lea    -0x3fc2e1(%rip),%rdi        # 404080 <payload>
  800361:	48 89 c1             	mov    %rax,%rcx
  800364:	48 c1 e1 06          	shl    $0x6,%rcx
  800368:	48 01 c1             	add    %rax,%rcx
  80036b:	48 8d 0c 48          	lea    (%rax,%rcx,2),%rcx
  80036f:	0f b7 c2             	movzwl %dx,%eax
  800372:	48 83 c2 01          	add    $0x1,%rdx
  800376:	0f b6 04 07          	movzbl (%rdi,%rax,1),%eax
  80037a:	48 01 c8             	add    %rcx,%rax
  80037d:	48 69 c0 83 00 00 00 	imul   $0x83,%rax,%rax
  800384:	48 69 c0 83 00 00 00 	imul   $0x83,%rax,%rax
  80038b:	48 39 d6             	cmp    %rdx,%rsi
  80038e:	75 d1                	jne    800361 <kernel+0x15>
  800390:	c3                   	ret
