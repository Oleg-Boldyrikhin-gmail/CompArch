;arrd.asm
;сравнение двух массивов 32-битных чисел до первого совпадения с определением индекса равных элементов
;compile:
;tasm
;tlink /3
.386
data	segment
	arr1 dd 1, 5, 7, 2
	arr2 dd 2, 4, 7, 1
	i dd ?
data	ends
code	segment use16
	assume cs:code, ds:data, es:data
begin:	mov dx, data
	mov ds, dx
	mov es, dx
	mov esi, offset arr1
	mov edi, offset arr2
	mov ecx, 4
	mov edx, ecx
	repne cmpsd
	sub edx,ecx
	mov i, edx
	mov ax, 4c00h
	int 21h
code	ends
	end begin