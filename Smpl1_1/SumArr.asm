;SumArr.asm
;суммирование двух массивов поэлементно
data	segment
	arr1 db 01h, 02h, 04h
	arr2 db 02h, 0FDh, 0A4h
	arr3 db 3 dup(?)
data	ends
code	segment
	assume cs:code, ds:data
begin:	mov dx, data
	mov ds, dx
	mov es, dx
	mov si, offset arr1
	mov di, offset arr3
	mov cx, 3
sloop:	lodsb
	add al, arr2[si-1]
	stosb
	loop sloop
	mov ax, 4c00h
	int 21h
code	ends
	end begin