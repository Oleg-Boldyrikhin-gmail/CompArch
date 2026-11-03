;invert.asm
;Inverting the source data if more than half of the bits in the next word have changed.
data	segment
	src dw 0111000111111111b
	    dw 0010100100000001b
	res dw ?
data	ends
code	segment
	assume cs:code, ds:data
begin:	mov dx, data
	mov ds, dx
	mov cx, 0Fh
	mov bx, 0
	mov ax, src
	xor ax, src+2
count:	shr ax, 1
	jnc next
	inc bx
next:	loop count
	mov ax, src+2
	cmp bx, 8
	jl skip
	not ax
skip:	mov res, ax
	mov ax, 4c00h
	int 21h
code	ends
	end begin