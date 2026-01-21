[org 0x0100]
jmp start

bel: db 07
data: times 2000 db '0'
buff: times 2000 db '0'
r_row: db 0
r_col: db 0
filename: 	db 20
			db 0
			times 20 db 0
cave: db'cave1.txt',0
file: db 'wall.txt',0			
err1_: db 'file not present',0
err2_: db 'file size is not sufficient',0
input: db 'enter file name : ',0
str1: db 'boulder dash --- NUCES addition',0
move: db 'move: arrow keys',0
quit: db 'quit: esc',0
score: db 'score: ',0
lives_: db 'lives: ',0
level: db 'level: ',0
crashed: db 'you crashed in boulder',0
won: db 'you have won the game',0
score_: dw 0
level_: db 49
exit_: db 'game exited',0
RLboundary: times 20 db '|', 0
score1: dw 0
lives: db 51,0
splash: db 'splash.txt', 0

;--------------------------------------------------------
delay: 
  ; Wait for 1000 milliseconds (1 second)
  mov cx, 60     ; Set delay in milliseconds
  mov ah, 86h      ; Function to wait for a specified number of milliseconds
  int 15h          ; Call the BIOS interrupt
 ret

;--------------------------------------------------------
print_score:
	push bp
	mov bp,sp
	pusha
	
	mov ax,0xb800
	mov es,ax
	mov ax,[bp+4]		;score
	mov bx,10		;for division
	mov cx,0
	
nextdigit:
	mov dx,0	;zero upper half of divident
	div bx		;divide by 10
	add dl,0x30	;convert digit into ascii value
	push dx		;save ascii on stack
	inc cx
	cmp ax,0	;is the quotient zero
	jnz nextdigit	;if not, divide again
	
	mov di,3856
nextpos:
	pop dx
	mov dh,0x07	;attribute
	mov [es:di],dx
	add di,2
	loop nextpos
	
	popa
	pop bp
	
	ret 2
		
;--------------------------------------------------------

draw_space:
	push bp
	mov bp,sp
	pusha
	; push cs
	; pop es
;to set cursor position	
; AH = 2
; DH = Row
; DL = Column
; BH = Page number
	mov ah,0x02
	mov dh,[bp+6]
	mov dl,[bp+4]
	mov bh,0
	int 10h
mov ah, 09h        ; function code for displaying a character
mov al, 0x20        ; ASCII code for character to be displayed
mov bh, 0         ; background color (black)
mov bl, 0xf       ; foreground color 
mov cx, 1
int 10h

	popa
	pop bp
	ret 4
;--------------------------------------------------------
draw_rockford:
	push bp
	mov bp,sp
	pusha
	;push cs
	;pop es
;to set cursor position	
; AH = 2
; DH = Row
; DL = Column
; BH = Page number
	mov ah,0x02
	mov dh,[bp+6]
	mov dl,[bp+4]
	mov bh,0
	int 10h
mov ah, 09h        ; function code for displaying a character
mov al, 0x02        ; ASCII code for character to be displayed
mov bh, 0         ; background color (black)
mov bl, 0xf       ; foreground color 
mov cx, 1
int 10h

	popa
	pop bp
	ret 4
;--------------------------------------------------------
clr_scr:

	push ax
	push di
	push cx
	
	mov ax,0xb800
	mov es,ax

	mov cx,2000
	mov di,0
	mov ax,0x0720
	
	rep stosw

	pop cx
	pop di
	pop ax
	
	ret
;-------------------------------------------------
PrintBorder:	push bp
		mov bp, sp
		push ax
		push cx
		push es
		push di
		mov ax, 0xb800
		mov es, ax 		; point es to video base

		mov al, 80 		; load al with columns per row
		mul byte [bp+12] 	; multiply with row number
		add ax, [bp+10] 	; add col
		shl ax, 1 		; turn into byte offset
		mov di, ax 		; point di to required location
		mov ah, [bp+4] 		; load attribute in ah
		mov cx, [bp+6]		; right col
		sub cx, [bp+10]		; subtracted with left col

topLine:	mov al, 0xDB 		; ASCII of '-'
		mov [es:di], ax 	; show this char on screen
		add di, 2 		; move to next screen location 
		loop topLine		; repeat the operation cx times

		mov cx, [bp+8]
		sub cx, [bp+12]		; subtract top row with bottom row
		;add di, 160

rightLine:	mov al, 0xDB 		; ASCII of '|'
		mov [es:di], ax 	; show this char on screen
		add di, 160 		; move to next screen location 	
		loop rightLine		; repeat the operation cx times
		
		mov cx, [bp+6]
		sub cx, [bp+10]
		sub di, 2

bottomLine:	mov al, 0xDB 		; ASCII of '-' is 2d
		mov [es:di], ax 	; show this char on screen
		sub di, 2 		; move to next screen location 
		loop bottomLine		; repeat the operation cx times

		mov cx, [bp+8]
		sub cx, [bp+12]
		;sub di, 160

leftLine:	mov al, 0xDB 		; ASCII of '|' is 7c
		mov [es:di], ax 	; show this char on screen
		sub di, 160 		; move to next screen location 		
		loop leftLine		; repeat the operation cx times

		pop di
		pop es
		pop cx
		pop ax
		pop bp
		ret 10
;--------------------------------------------------
printstr:
	push bp
	mov bp,sp
	pusha
	
	mov ah,0x13		;video
	mov dx,[bp+4]	;cursor position
	mov al,dl
	mov bh,0
	mov bl,7
	mov dx,[bp+6]	;row,column
	mov cx,[bp+8]	;length of string
	push cs
	pop es
	mov bp,[bp+10]	;message
	int 0x10
	
	popa
	pop bp
	ret 8
	;-------------------------------------------------
printstr1:
	push bp
	mov bp,sp
	pusha
	
	mov ah,0x13
	mov dx,[bp+4]	;cursor position
	mov al,dl
	mov bh,0
	mov bl,4
	mov dx,[bp+6]	;row,column
	mov cx,[bp+8]	;length of string
	push ds
	pop es
	mov bp,[bp+10]	;message
	int 0x10
	
	popa
	pop bp
	ret 8
;---------------------------------------------	
err1:
	push err1_		;error message 1
	mov ax,16		;length
	push ax
	mov ax,0x0aba	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	jmp terminate	;end program
;--------------------------------------------
err2:
	push err2_		;error message 2
	mov ax,27		;length
	push ax
	mov ax,0x0aba	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	jmp terminate	;end program
;---------------------------------------------
start:

mov word[score_],0

pusha

check_file1:
	
		mov dx,splash	; file to be opened
		mov al,0		; read-only mode
		mov ah,3dh		; DOS function to open file
		int 21h		
		; if there is an error opening the file, jump to error 1
		jc err1

		mov cx,1600		; no of bytes to read
		mov bx,ax		; file handler in bx
		mov ah,3fh		; DOS function to get file size
		mov dx,buff
		int 21h
		; if there is an error getting the file size or file size is not sufficient, jump to error 2
		jc err1
		cmp ax,1600
		jl err2

		; close file
		mov ah,3eh			; function for file closing
		mov bx,ax			; moving file handler in bx
		int 21h

		call clr_scr
		mov ax,0xb800
		mov es,ax
		
		mov bh,0
		mov dx, splash
		mov al, 0
		mov ah, 3dh
		int 21h
		
;hide cursor		
mov ah, 01h     ; set function to change cursor shape
mov cx, 2607h   ; set cursor shape to invisible
int 10h         ; call interrupt 10h


;read the file into the data block we have created
mov ah, 3fh
mov bx, ax
mov dx, buff
mov cx, 1600
int 21h

;print the characters in the data block
mov ah, 02h    ;set cursor position
mov bh, 0
mov dh, 0
mov dl, 0
int 10h

mov si, buff    ;address of our data
mov cx, 1600    ;no. of bytes of data
mov dh,3
mov dl,1
check1_:
;to set cursor position	
; AH = 2
; DH = Row
; DL = Column
; BH = Page number
	mov ah,0x02	
	mov bh,0
	int 10h

push cx

cmp byte[si], 'x'
je print_dirt1

cmp byte[si], 'W'
je print_wall1

;jump to next character if none of the above cases matched
jmp nextchar1


print_dirt1:

mov ah, 09h        ; function code for displaying a character
mov al, 0xb1        ; ASCII code for character to be displayed
mov bh, 0         ; background color (black)
mov bl, 0x7 
mov cx,1        ; foreground color (red)
int 10h

jmp nextchar1

print_wall1:

mov ah, 09h        ; function code for displaying a character
mov al, 0xdb        ; ASCII code for character to be displayed
mov bh, 0         ; background color (black)
mov bl, 0x4        ; foreground color 
mov cx,1
int 10h

jmp nextchar1

nextchar1:
pop cx

cmp dl,79
jne same1
mov dl,1
inc dh
add si,2
jmp next1_
same1:
inc dl
inc si
next1_:
sub cx, 1
jnz check1_

;close the file
mov bx, ax
mov ah, 3eh
int 21h
call delay

popa

call clr_scr

;---------------------------------------------

input_:
	push input		;input message
	mov ax,18		;size
	push ax
	mov ax,0x0aba	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	
	
	;input filename
	mov ah, 0ah			;service to take input
	mov dx,filename		;the string will be placed at the location of filename
	int 21h
;---------------------------------------------
	; checking if file exists or if there are size issues
	check_file:
		mov bh,0
		mov bl,[filename+1]
		cmp bl,0
		je default1
		add bl,2
		mov byte[filename+bx],0
		mov dx,filename+2	; file to be opened
		jmp here1
	default1:
		mov dx,cave
	here1:	
		mov al,0		; read-only mode
		mov ah,3dh		; DOS function to open file
		int 21h		
		; if there is an error opening the file, jump to error 1
		jc err1

		mov cx,1600		; no of bytes to read
		mov bx,ax		; file handler in bx
		mov ah,3fh		; DOS function to get file size
		mov dx,data
		int 21h
		; if there is an error getting the file size or file size is not sufficient, jump to error 2
		jc err1
		cmp ax,1600
		jl err2

		; close file
		mov ah,3eh			; function for file closing
		mov bx,ax			; moving file handler in bx
		int 21h

				
	;------------------------------------------------------	
	;print boulder dash nuces addition	
	push str1		;input message
	mov ax,31		;size
	push ax
	mov ax,0x0015	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	
	;print move: arrow keystroke
	push move		;input message
	mov ax,16		;size
	push ax
	mov ax,0x0100	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	
	;print quit:esc
	push quit		;input message
	mov ax,9		;size
	push ax
	mov ax,0x0145	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	
	;print lives
	push lives_
	mov ax,7		;size
	push ax
	mov ax,0x1840	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	push lives
	mov ax,2		;size
	push ax
	mov ax,0x1847;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
		
	;print score
	push score
	mov ax,7 		;size
	push ax
	mov ax,0x1800	;row column 
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	
	mov ax,[score_]
	push ax
	call print_score
	
	
	;print level
	push level
	mov ax,7 		;size
	push ax
	mov ax,0x1820	;row column 
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	push level_
	mov ax,1 		;size
	push ax
	mov ax,0x1828	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
				
;-------------------------------------------------------
;again opening file
		
		mov bh,0
		mov bl,[filename+1]
		cmp bl,0
		je default		
		add bl,2
		mov byte[filename+bx],0
		mov dx, filename+2
		jmp here
	default:
		mov dx,cave
	here:
		mov al, 0
		mov ah, 3dh
		int 21h
		
;hide cursor		
mov ah, 01h     ; set function to change cursor shape
mov cx, 2607h   ; set cursor shape to invisible
int 10h         ; call interrupt 10h


;read the file into the data block we have created
mov ah, 3fh
mov bx, ax
mov dx, data
mov cx, 1600
int 21h

;print the characters in the data block
mov ah, 02h    ;set cursor position
mov bh, 0
mov dh, 0
mov dl, 0
int 10h

mov si, data    ;address of our data
mov cx, 1600    ;no. of bytes of data
mov dh,3
mov dl,1
check:
;to set cursor position	
; AH = 2
; DH = Row
; DL = Column
; BH = Page number
	mov ah,0x02	
	mov bh,0
	int 10h

push cx

cmp byte[si], 'x'
je print_dirt

cmp byte[si], 'R'
je print_rockford

cmp byte[si], 'T'
je print_target

cmp byte[si], 'W'
je print_wall

cmp byte[si], 'B'
je print_boulder

cmp byte[si], 'D'
je print_diamond

;jump to next character if none of the above cases matched
jmp nextchar
cld

print_dirt:

mov ah, 09h        ; function code for displaying a character
mov al, 0xb1        ; ASCII code for character to be displayed
mov bh, 0         ; background color (black)
mov bl, 0x7 
mov cx,1        ; foreground color (red)
int 10h

jmp nextchar

print_rockford:

push ax
push bx
mov ah,0x03		;service that returs the row n col of cursor
mov bh,0		;pg no
int 10h
mov [r_row],dh	;row
mov [r_col],dl	;col
pop ax
pop bx 

mov ah, 09h        ; function code for displaying a character
mov al, 0x02        ; ASCII code for character to be displayed
mov bh, 0         ; background color (black)
mov bl, 0xf       ; foreground color 
mov cx,1
int 10h

jmp nextchar

print_target:

mov ah, 09h        ; function code for displaying a character
mov al, 0x7f        ; ASCII code for character to be displayed
mov bh, 0         ; background color (black)
mov bl, 0x3       ; foreground color 
mov cx,1
int 10h

jmp nextchar

print_wall:

mov ah, 09h        ; function code for displaying a character
mov al, 0xdb        ; ASCII code for character to be displayed
mov bh, 0         ; background color (black)
mov bl, 0x4        ; foreground color 
mov cx,1
int 10h

jmp nextchar

print_boulder:

mov ah, 09h        ; function code for displaying a character
mov al, 0x09        ; ASCII code for character to be displayed
mov bh, 0         ; background color (black)
mov bl, 0x6        ; foreground color
mov cx,1 
int 10h

jmp nextchar

print_diamond:

mov ah, 09h        ; function code for displaying a character
mov al, 0x04        ; ASCII code for character to be displayed
mov bh, 0         ; background color (black)
mov bl, 0xe        ; foreground color 
mov cx,1
int 10h

jmp nextchar

nextchar:
pop cx

cmp dl,79
jne same
mov dl,1
inc dh
add si,2
jmp next1
same:
inc dl
inc si
next1:
sub cx, 1
jnz check

;-------------------------------------------------
;print boundary 
	mov ax, 2;--------> top row [bp+12]
	push ax
	mov ax, 0;-------> left col [bp+10]
	push ax
	mov ax, 23;-------> bottom row[bp+8]
	push ax
	mov ax, 80;--------> right col [bp+6]
	push ax
	mov ax, 0x14;------> red on blue
	push ax;---------> push attribute [bp+4]
	call PrintBorder
;-----------------------------------------------------
;close the file
mov bx, ax
mov ah, 3eh
int 21h
jmp getkey
;------------------------------------------------
getbell:
		mov ah, 0x13 		
 		mov al, 1 		
 		mov bh, 0 		
 		mov bl, 7 		
 		mov dx, 0x0004
 		mov cx, 1 	
 		push cs
 		pop es 		
 		mov bp, bel 	
 		int 0x10 	
getkey:
mov ah,0	;service 0 ....get keystroke
int 0x16	;bios keyboard service

cmp ah,72	;scan code of up
jne checknext1
jmp up

checknext1:
cmp ah,80    ;scan code of down
jne checknext2
jmp down

checknext2:
cmp ah,75	;scan code of left
jne checknext3
jmp left

checknext3:
cmp ah,77	;scan code of right
jne checknext4
jmp right

checknext4:
cmp ah,1	;is esc pressed
je exit1
exit1:
	jmp exit

jmp getkey
;-----------------------------------------------
up:	

mov ax,0xb800
mov es,ax

; check if there is no wall above the rockford
	cmp byte[r_row], 3
	jle getkey 
	; if row <= 1, there is a wall above, so do nothing and wait for the next keystroke
		mov bl,[r_row]
		mov bh,0
		sub bx,1	;new row to be
		
		mov ah,0
		mov al,80 		; load al with columns per row
		mul bl 			; multiply with row number
		mov dh,0
		mov dl,[r_col]
		add ax,dx 		; add col
		shl ax, 1 		; turn into byte offset
		
	;comparing if the above row is wall or boulder
		mov bx,ax
		
		;mov dh,0
		mov dl,[es:bx]
		
		cmp dl,	0xdb	;wall
		je getbell
		
		cmp dl,0x09		;boulder
		jne check1
		jmp getbell ;;;new line
		sub word[lives],1
		mov bx,[lives]
		
	push lives
	mov ax,1		;size
	push ax
	mov ax,0x1847	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
		
		cmp bx,48
		jne up_
	
		call clr_scr
		push crashed
		mov ax,21		;length
		push ax
		mov ax,0x0aba	;row column
		push ax
		mov ax,1		;cursor position
		push ax
		call printstr
		
		call delay
		
		jmp exit
		
	check1:
		
		cmp dl,0x04		;diamond
		jne check2
		
		add word[score_],1
	;print score
	
	mov ax,[score_]
	push ax
	call print_score
				
	check2:	
		cmp dl,0x7f		;target
		jne up_
		add byte[level_],1
		call clr_scr
		push won
		mov ax,21		;length
		push ax
		mov ax,0x0aba	;row column
		push ax
		mov ax,1		;cursor position
		push ax
		call printstr
		
		call delay
		jmp start
	up_:	
	; otherwise, update the position of the rockford by subtracting 1 from the row
	
		mov ah,0
		mov al,[r_row]
		push ax
		mov ah,0
		mov al,[r_col]
		push ax
		call draw_space
		
		sub byte[r_row], 1
		mov ah,0
		mov al,[r_row]
		push ax
		mov ah,0
		mov al,[r_col]
		push ax
		call draw_rockford
		
		;checking if there is a boulder above rockford
		mov bl,[r_row]
		mov bh,0
		sub bx,1	;new row to be
		
		mov ah,0
		mov al,80 		; load al with columns per row
		mul bl 			; multiply with row number
		mov dh,0
		mov dl,[r_col]
		add ax,dx 		; add col
		shl ax, 1 		; turn into byte offset
		
		mov bx,ax
		
		;mov dh,0
		mov dl,[es:bx]
		
		cmp dl,0x09		;boulder
		jne getkey
		mov ah, 0x13 		
 		mov al, 1 		
 		mov bh, 0 		
 		mov bl, 7 		
 		mov dx, 0x0004
 		mov cx, 1 	
 		push cs
 		pop es 		
 		mov bp, bel 	
 		int 0x10 	
		sub word[lives],1
		mov bx,[lives]
		
	push lives
	mov ax,1		;size
	push ax
	mov ax,0x1847	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
		
		cmp bx,48
		jne getkey
		
		call clr_scr
		push crashed
		mov ax,22		;length
		push ax
		mov ax,0x0aba	;row column
		push ax
		mov ax,1		;cursor position
		push ax
		call printstr
		
		call delay
		
		jmp exit
	
;----------------------------------------------------
down:
;this checks if their is no wall below the rockford then
;it moves the rockford down

mov ax,0xb800
mov es,ax

; check if there is no wall below the rockford
	cmp byte[r_row], 24
	jge getkey 
	; if row <= 1, there is a wall above, so do nothing and wait for the next keystroke
		mov bl,[r_row]
		mov bh,0
		add bx,1	;new row to be
	
		mov ah,0
		mov al, 80 		; load al with columns per row
		mul bl 			; multiply with row number
		mov dh,0
		mov dl,[r_col]
		add ax,dx 		; add col
		shl ax, 1 		; turn into byte offset
	;comparing if the above row is wall or boulder
		mov bx,ax
		mov dh,0
		mov dl,[es:bx]
		
		cmp dl,0xdb
		je getbell
		
		cmp dl,0x09
		jne check1_1
		jmp getbell ;;;new line
		sub word[lives],1
		mov bx,[lives]
	push lives
	mov ax,1		;size
	push ax
	mov ax,0x1847	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
		cmp bx,48
		jne down_
				
		call clr_scr
		push crashed
		mov ax,22		;length
		push ax
		mov ax,0x0aba	;row column
		push ax
		mov ax,1		;cursor position
		push ax
		call printstr
		
		call delay
		
		jmp exit
		
	check1_1:
		
		cmp dl,0x04
		jne check2_2
		
		add word[score_],1
	;print score
	
	mov ax,[score_]
	push ax
	call print_score
				
	check2_2:	
		cmp dl,0x7f
		jne down_
		add byte[level_],1
		call clr_scr
		push won
		mov ax,21		;length
		push ax
		mov ax,0x0aba	;row column
		push ax
		mov ax,1		;cursor position
		push ax
		call printstr
		call delay
		jmp start
	down_:	
	; otherwise, update the position of the rockford by subtracting 1 from the row
	 
		mov ah,0
		mov al,[r_row]
		push ax
		mov ah,0
		mov al,[r_col]
		push ax
		call draw_space
		
		add byte[r_row], 1
		
		mov ah,0
		mov al,[r_row]
		push ax
		mov ah,0
		mov al,[r_col]
		push ax
		call draw_rockford
		
	;checking if there is a boulder above rockford
		mov bl,[r_row]
		mov bh,0
		sub bx,1	;upper row
	
		mov ah,0
		mov al, 80 		; load al with columns per row
		mul bl 			; multiply with row number
		mov dh,0
		mov dl,[r_col]
		add ax,dx 		; add col
		shl ax, 1 		; turn into byte offset
	
		mov bx,ax
		mov dh,0
		mov dl,[es:bx]
		cmp dl,0x09	
		jne getkey
		
	mov ah, 0x13 		
 	mov al, 1 		
 	mov bh, 0 		
 	mov bl, 7 		
 	mov dx, 0x0004
 	mov cx, 1 	
 	push cs
 	pop es 		
 	mov bp, bel 	
 	int 0x10 	

		sub word[lives],1
		mov bx,[lives]
	push lives
	mov ax,1		;size
	push ax
	mov ax,0x1847	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	
		cmp bx,48
		jne getkey
		
		call clr_scr
		push crashed
		mov ax,22		;length
		push ax
		mov ax,0x0aba	;row column
		push ax
		mov ax,1		;cursor position
		push ax
		call printstr
		
		call delay
		
		jmp exit
;-----------------------------------------------------
right:
;this checks if their is no wall on the left of the rockford 
;then it moves the rockford to left

mov ax,0xb800
mov es,ax

; check if there is no wall at the right of the rockford
	cmp byte[r_col], 79
	jge getkey 
	
	; if row <= 1, there is a wall above, so do nothing and wait for the next keystroke
		mov bl,[r_row]
		mov bh,0
		
		mov ah,0
		mov al, 80 		; load al with columns per row
		mul bl 			; multiply with row number
		mov dh,0
		mov dl,[r_col]
		add dl,1
		add ax,dx 		; add col
		shl ax, 1 		; turn into byte offset
	;comparing if the above row is wall or boulder
		mov bx,ax
		mov dh,0
		mov dl,[es:bx]
		
		cmp dl,0xdb		
		je getbell
		
		cmp dl,0x09
		jne check1_3
		jmp getbell ;;;new line
		sub word[lives],1
		mov bx,[lives]
	push lives
	mov ax,1		;size
	push ax
	mov ax,0x1847	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
		cmp bx,48
		jne right_
		
		call clr_scr
		push crashed
		mov ax,22		;length
		push ax
		mov ax,0x0aba	;row column
		push ax
		mov ax,1		;cursor position
		push ax
		call printstr
		
		call delay
				
		jmp exit
		
	check1_3:
		
		cmp dl,0x04
		jne check2_3
		
		add word[score_],1
	;print score

	mov ax,[score_]
	push ax
	call print_score
				
				
	check2_3:	
		cmp dl,0x7f
		jne right_
		add byte[level_],1
		call clr_scr
		push won
		mov ax,21		;length
		push ax
		mov ax,0x0aba	;row column
		push ax
		mov ax,1		;cursor position
		push ax
		call printstr
		call delay
		jmp start
	right_:	
	; otherwise, update the position of the rockford by subtracting 1 from the row
	 
		mov ah,0
		mov al,[r_row]
		push ax
		mov ah,0
		mov al,[r_col]
		push ax
		call draw_space
		
		mov ah,0
		mov al,[r_row]
		push ax
		add byte[r_col], 1
		mov ah,0
		mov al,[r_col]
		push ax
		call draw_rockford
		
	;checking if there is a boulder above rockford
		mov bl,[r_row]
		mov bh,0
		sub bx,1	;upper row
	
		mov ah,0
		mov al, 80 		; load al with columns per row
		mul bl 			; multiply with row number
		mov dh,0
		mov dl,[r_col]
		add ax,dx 		; add col
		shl ax, 1 		; turn into byte offset
	
		mov bx,ax
		mov dh,0
		mov dl,[es:bx]
		cmp dl,0x09
		jne getkey
		
		mov ah, 0x13 		
 		mov al, 1 		
 		mov bh, 0 		
 		mov bl, 7 		
 		mov dx, 0x0004
 		mov cx, 1 	
 		push cs
 		pop es 		
 		mov bp, bel 	
 		int 0x10 	

		sub word[lives],1
		mov bx,[lives]
		push lives
	mov ax,1		;size
	push ax
	mov ax,0x1847	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
		
		cmp bx,48
		jne getkey
				
		call clr_scr
		push crashed
		mov ax,22		;length
		push ax
		mov ax,0x0aba	;row column
		push ax
		mov ax,1		;cursor position
		push ax
		call printstr
		
		call delay
		
		jmp exit
;-----------------------------------------------------
left:
;this checks if their is no wall on the right of the rockford 
;then it moves the rockford to right

mov ax,0xb800
mov es,ax

; check if there is no wall at the right of the rockford
	cmp byte[r_col], 1
	jle getkey 
	
	; if row <= 1, there is a wall above, so do nothing and wait for the next keystroke
		mov bl,[r_row]
		mov bh,0
		
		mov ah,0
		mov al, 80 		; load al with columns per row
		mul bl 			; multiply with row number
		
		mov dh,0
		mov dl,[r_col]
		sub dl,1
		
		add ax,dx 		; add col
		shl ax, 1 		; turn into byte offset
	;comparing if the above row is wall or boulder
		mov bx,ax
		mov dh,0
		mov dl,[es:bx]
		
		cmp dl,0xdb
		je getbell
		
		cmp dl,0x09
		jne check1_2
		jmp getbell ;;;new line
		sub word[lives],1
		mov bx,[lives]
		push lives
	mov ax,1		;size
	push ax
	mov ax,0x1847	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	
		cmp bx,48
		jne left_
		
		call clr_scr
		push crashed
		mov ax,22		;length
		push ax
		mov ax,0x0aba	;row column
		push ax
		mov ax,1		;cursor position
		push ax
		call printstr
		call delay
		jmp exit
		
	check1_2:
		
		cmp dl,0x04
		jne check2_
		
		add word[score_],1
	;print score
	
	mov ax,[score_]
	push ax
	call print_score			
				
	check2_:	
		cmp dl,0x7f
		jne left_
		add byte[level_],1
		call clr_scr
		push won
		mov ax,21		;length
		push ax
		mov ax,0x0aba	;row column
		push ax
		mov ax,1		;cursor position
		push ax
		call printstr
		call delay
		jmp start
	left_:	
	; otherwise, update the position of the rockford by subtracting 1 from the row
	 
		mov ah,0
		mov al,[r_row]
		push ax
		mov ah,0
		mov al,[r_col]
		push ax
		call draw_space
		
		sub byte[r_col], 1
		mov ah,0
		mov al,[r_row]
		push ax
		mov ah,0
		mov al,[r_col]
		push ax
		call draw_rockford
		
		
	;checking if there is a boulder above rockford
		mov bl,[r_row]
		mov bh,0
		sub bx,1	;upper row
	
		mov ah,0
		mov al, 80 		; load al with columns per row
		mul bl 			; multiply with row number
		mov dh,0
		mov dl,[r_col]
		add ax,dx 		; add col
		shl ax, 1 		; turn into byte offset
	
		mov bx,ax
		mov dh,0
		mov dl,[es:bx]
		cmp dl,0x09
		jne getkey
		
		mov ah, 0x13 		
 		mov al, 1 		
 		mov bh, 0 		
 		mov bl, 7 		
 		mov dx, 0x0004
 		mov cx, 1 	
 		push cs
 		pop es 		
 		mov bp, bel 	
 		int 0x10 	

		sub word[lives],1
		mov bx,[lives]
		
		push lives
	mov ax,1		;size
	push ax
	mov ax,0x1847	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
		
		cmp bx,48
		jne getkey
			
		call clr_scr
		push crashed
		mov ax,22		;length
		push ax
		mov ax,0x0aba	;row column
		push ax
		mov ax,1		;cursor position
		push ax
		call printstr
		
		call delay
		
		jmp exit
;-----------------------------------------------------
exit:
	call clr_scr
	
	push exit_		;error message 1
	mov ax,11		;length
	push ax
	mov ax,0x0aba	;row column
	push ax
	mov ax,1		;cursor position
	push ax
	call printstr
	
;-----------------------------------------------------
terminate:
	mov ax,0x4c00
	int 21h
