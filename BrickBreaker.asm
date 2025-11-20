[org 0x0100]
	JMP start
BrickGrid: 	times 2000 db	0 ;1brick = 4cells [never dwar on add rows!!!] [0103->4EA]
GridUpdate:		dw 0
Paddle_Pos: 	dw 3912
Ball_Pos:		dw 2162
Ball_XV:		dw 0
Ball_YV:		dw 1
oldisr:			dd 0


makeBrickGridArray:
	pusha
	
	mov dx, 0
	mov bx, 0
	mov cx, 480
	BrickGridArray_loop:
		cmp dx, 0
		je no1s
		mov byte [BrickGrid + bx + 0], 1
		mov byte [BrickGrid + bx + 1], 1
		mov byte [BrickGrid + bx + 2], 1
		;mov byte [BrickGrid + bx + 3], 1
		add bx, 3
		no1s:
		; inc bx
		; inc bx
		; inc bx
		; inc bx
		
		
		;change dx
		cmp dx, 0
		je movdx1
		jne movdx0
		
		wapis:
		
		
		push ax
		push dx
		push cx
		mov ax, bx     
		mov dx, 0      
		mov cx, 80     ; use cx as divisor instead
		div cx 
		cmp dx, 0
		jne noadd80inbx1
		add bx, 80
		noadd80inbx1:
		pop cx
		pop dx
		pop ax
				
		loop BrickGridArray_loop
		
	popa
	ret
	
	movdx1:
		mov dx, 1
		inc bx
		
		push ax
		push dx
		push cx
		mov ax, bx     ; move bx to ax for division
		mov dx, 0      ; clear dx (so dx:ax = bx)
		mov cx, 80     ; use cx as divisor instead
		div cx 
		cmp dx, 0
		jne noadd80inbx
		add bx, 80
		noadd80inbx:
		pop cx
		pop dx
		pop ax
		jmp wapis
	movdx0:
		mov dx, 0
		jmp wapis
		
		
makeBrickGridArrayWithOneBrick:
	pusha
	
	;;;set these values fr win test!
	;;;     Paddle_Pos: 	dw 3910
    ;;;     Ball_Pos:		dw 2082
    ;;;     Ball_XV:		dw 0
    ;;;     Ball_YV:		dw -1
	mov bx, 241
	mov byte [BrickGrid + bx + 0], 1
	mov byte [BrickGrid + bx + 1], 1
	mov byte [BrickGrid + bx + 2], 1
		
	popa
	ret
	
		
DrawBricks:
	pusha
	push es
	push ds
	
	mov ax, 0xB800
	mov es, ax
	
	mov ax, 0x0720
	mov cx, 2000
	xor di, di
	rep stosw
	
	
	mov al, 0xB2
	mov ah, 0x4
	xor bx, bx
	mov cx, 1000
	xor di, di
	main_drawing_loop:
		mov dl, [BrickGrid + bx]
		cmp dl, 1
		jne dont_drawOnThisCell
		
		mov [es:di], ax
		dont_drawOnThisCell:
		
		inc bx
		add di, 2
		loop main_drawing_loop
	
	
	pop ds
	pop es
	popa
	ret
	
UpdateBrickGrid:
	pusha
	
	mov word [GridUpdate], 1
	;[Ball_Pos] kay consecutive all(3) 1s ko 0s krna hai!!
	mov byte[di], 0
	
	cmp byte [di + 1], 1
	jne check_grid_2
	
	
	mov byte[di + 1], 0
	
	cmp byte [di + 2], 1
	jne check_grid_2
	
	mov byte[di + 2], 0
	
	check_grid_2:
	
	cmp byte [di - 1], 1
	jne no_grid_change
	
	mov byte[di - 1], 0
	
	cmp byte [di - 2], 1
	jne no_grid_change
	
	mov byte[di - 2], 0
	
	no_grid_change:
	popa
	ret

kbisr:        
	pusha
    push es 

	mov  ax, 0xb800 
	mov  es, ax             ; point es to video memory 

	in   al, 0x60           ; read a char from keyboard port 
	cmp  al, 0x4D          ; has the Right Arrow pressed 
	jne  nextcmp            ; no, try next comparison 

	cmp word[Paddle_Pos],3982
	jae no_paddle_movement
	add word[Paddle_Pos], 2
	jmp  terminateKbisr               ; leave interrupt routine 
 
	nextcmp:      
	cmp  al, 0x4B           ; has the Left Arrow pressed 
	jne  nomatch           ; no, try next comparison 

	cmp word[Paddle_Pos],3840
	jbe no_paddle_movement
	sub word[Paddle_Pos], 2
	jmp  terminateKbisr               ; leave interrupt routine 

	no_paddle_movement:
	nomatch:      
	pop  es 
	popa 
	jmp  far [cs:oldisr]    ; call the original ISR 
 
	terminateKbisr:         
		mov  al, 0x20 
		out  0x20, al           ; send EOI to PIC 

		pop  es 
		popa 
		iret    

; MovePaddle: ;do with hooking to remove delay!
	; pusha
	
	; check_paddle_move:
    ; mov  ah, 01h
    ; int  16h
    ; jz   no_paddle_move      ; ZF=1 -> no key, continue animation

    ; mov  ah, 00h
    ; int  16h                 ; read key (AL = ASCII, AH = scan code)

    ;;;;process AL or AH here...
    ; cmp  ah, 4Bh             ; left arrow scan code
    ; jne   no_move_left
	; sub word[Paddle_Pos], 6
	
	; no_move_left:
    ; cmp  ah, 4Dh             ; right arrow
    ; jne   no_paddle_move
	; add word[Paddle_Pos], 6
	
	; no_paddle_move:
	; popa
	; ret
		
MakePaddle:
	pusha
	push es
	push ds
	
	mov ax, 0xB800
	mov es, ax
	
	mov ax, 0x720
	mov cx, 80
	mov di, 3840
	rep stosw
	
	mov cx, 8
	mov di, [Paddle_Pos];;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;check it between last line limits too
	mov al, 219
	mov ah, 0x1
	
	Padel_maker:
		mov [es:di],ax
		add di, 2
		loop Padel_maker
	
	pop ds
	pop es
	popa
	ret
	
RemoveBall:
	pusha
	push es
	
	mov ax, 0xB800
	mov es, ax
	
	mov al, ' '
	mov ah, 0x2
	mov di, [Ball_Pos]
	mov [es:di], ax
	
	pop es
	popa
	ret
	
	
DrawBall:
	pusha
	push es
	
	mov ax, 0xB800
	mov es, ax
	
	mov al, 0xDC
	mov ah, 0x2
	mov di, [Ball_Pos]
	mov [es:di], ax
	
	pop es
	popa
	ret 

UpdateBXY:
	pusha
	
	mov di, [Ball_Pos]
	;First compare di walls (%160 for left wall | %158 for right wall)
	xor dx, dx
	mov ax, di
	mov bx, 160
	div bx
	
	cmp  dx, 0         ; left wall (column 0)
	je   hit_wall

	;add di, 4 ;1 agy check: wall feel aye gi
	cmp  dx, 158       ; right wall (column 79 × 2 bytes = 158)
	je   hit_wall
	
	;mov dx, [Ball_Pos];;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	cmp dx, 2
	jb NoWallHit ;never chekced ig...
	cmp di, 156
	jb hit_Upper_wall
	
	jmp NoWallHit
	
	
	hit_wall:
	
	cmp word [Ball_XV], 0 ;should never happen waise..
	je terminateUpdateBXYtemp1
	
	cmp word [Ball_XV], 1
	jne checkfor_X2
	
	mov word [Ball_XV], -1
	jmp terminateUpdateBXYtemp1
	
	checkfor_X2:
	cmp word [Ball_XV], 2
	jne checkfor_XNeg1
	
	mov word [Ball_XV], -2
	jmp terminateUpdateBXYtemp1
	
	checkfor_XNeg1:
	cmp word[Ball_XV], -1
	jne checkfor_XNeg2
	
	mov word [Ball_XV], 1
	jmp terminateUpdateBXYtemp1
	
	checkfor_XNeg2:
	cmp word [Ball_XV], -2
	jne terminateUpdateBXYtemp1;;;;;;;;;;;;;;;;;;;;;;;
	
	mov word [Ball_XV], 2
	jmp terminateUpdateBXYtemp1
	
	
	hit_Upper_wall:
	;dy = -dy
	
	;update grid here bhi bro:
	mov di, [Ball_Pos]
	shr di, 1
	cmp di, 1000 ;not reached the upper half
	ja conti5
	
	add di, BrickGrid
	
	cmp byte [di], 1
	jne conti5
	
	call UpdateBrickGrid
	
	conti5:
	mov ax, [Ball_YV]
	neg ax
	mov [Ball_YV], ax
	jmp NoWallHit;;;ta k 1st row ki bricks b check ho jayen!!!
	
	terminateUpdateBXYtemp1:
	    jmp terminateUpdateBXYtemp
	
	
	NoWallHit:
	;Then compare [es:di] with [Bricks] mov al, 219 and mov ah, 0x4 (cmp with ax)
	;Or: instead of screen, cmp with BrickGrid Array
	;mehtod: shr di ==> index in Grid [check for 1 or 0 on this index]
	
	;;2nd Method:
	mov di, [Ball_Pos]
	shr di, 1
	cmp di, 1000 ;not reached the upper half
	ja NoBrickHit
	
	add di, BrickGrid
	
	cmp byte [di], 1
	jne NoBrickHit
	
	call UpdateBrickGrid ;use this->di....
	cmp word[Ball_YV], 1
	jne checkfor_YNeg1
	
	mov word[Ball_YV], -1
	jmp terminateUpdateBXYtemp
	
	checkfor_YNeg1:
	cmp word[Ball_YV], -1
	jne terminateUpdateBXYtemp;;;;;;;;;;;;;;;;;;;;;;;;;
	
	mov word[Ball_YV], 1
	jmp terminateUpdateBXYtemp
	
	terminateUpdateBXYtemp:
	    jmp terminateUpdateBXY
	
	
	NoBrickHit:
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	;Then compare [Ball_Pos] with [Paddle_Pos, +8*2] 
	mov di, [Ball_Pos]
	add di, 160 ;ta k paddle k andar na ghusy ball!!
	mov si, [Paddle_Pos]
	
	cmp si, di
	jne ckeckPaddlePlus7
	
	cmp word[Ball_XV], 0
	jne conti
	
	mov word[Ball_XV], -1
	mov ax, [Ball_YV];BYV = -BYV
	neg ax
	mov [Ball_YV], ax
	jmp terminateUpdateBXY
	
	conti:
	cmp word [Ball_XV], 2
	je BXV2Case ;cant multiply 2 in this case
	cmp word [Ball_XV], -2
	je BXV2Case
	mov ax, [Ball_XV];BXV = 2BXV
	add ax, ax
	;neg ax
	mov [Ball_XV], ax
	mov ax, [Ball_YV];BYV = -BYV
	neg ax
	mov [Ball_YV], ax
	jmp terminateUpdateBXY
	
	ckeckPaddlePlus7:
	add si, 2
	cmp di, si ;+1 position block of paddle
	jne ckeckPaddlePlus6
	
	cmp word[Ball_XV], 0
	jne conti1
	
	mov word[Ball_XV], -1
	mov ax, [Ball_YV];BYV = -BYV
	neg ax
	mov [Ball_YV], ax
	jmp terminateUpdateBXY
	
	conti1:
	cmp word [Ball_XV], 2
	je BXV2Case ;cant multiply 2 in this case
	cmp word [Ball_XV], -2
	je BXV2Case
	mov ax, [Ball_XV];BXV = -BXV
	add ax, ax
	;neg ax
	mov [Ball_XV], ax
	mov ax, [Ball_YV];BYV = -BYV
	neg ax
	mov [Ball_YV], ax
	jmp terminateUpdateBXY
	
	BXV2Case:
	mov ax, [Ball_XV] ;2 -> 1, -2 -> -1
	
	cmp ax, 2
	jne check_BXV2Case_Neg2
	mov ax, 1
	mov [Ball_XV], ax
	mov ax, [Ball_YV];BYV = -BYV
	neg ax
	mov [Ball_YV], ax
	
	check_BXV2Case_Neg2:
	cmp ax, -2
	jne no_change_BXV2Case
	mov ax, -1
	mov [Ball_XV], ax
	mov ax, [Ball_YV];BYV = -BYV
	neg ax
	mov [Ball_YV], ax
	
	
	no_change_BXV2Case
	jmp terminateUpdateBXY
	
	ckeckPaddlePlus6:
	;check bw 2<->6 (4<->12)
	add si, 2
	cmp di, si
	jb BallBelow2
	add si, 6
	cmp di, si
	ja BallAbove6
	
	;mov ax, [Ball_XV];BXV = BXV
	;neg ax
	;mov [Ball_XV], ax
	mov ax, [Ball_YV];BYV = -BYV
	neg ax
	mov [Ball_YV], ax
	jmp terminateUpdateBXY
	
	BallBelow2:
	BallAbove6:
	;7 and 8 (14 and 16)
	
	add si, 2
	cmp di, si
	jne ckeckPaddlePlus16
	
	cmp word[Ball_XV], 0
	jne conti2
	
	mov word[Ball_XV], 1
	mov ax, [Ball_YV];BYV = -BYV
	neg ax
	mov [Ball_YV], ax
	jmp terminateUpdateBXY
	
	conti2:
	cmp word [Ball_XV], 2
	je BXV2Case ;cant multiply 2 in this case
	cmp word [Ball_XV], -2
	je BXV2Case
	mov ax, [Ball_XV];BXV = 2BXV
	add ax, ax
	;neg ax
	mov [Ball_XV], ax
	mov ax, [Ball_YV];BYV = -BYV
	neg ax
	mov [Ball_YV], ax
	jmp terminateUpdateBXY
	
	
	ckeckPaddlePlus16:
	add si, 2
	cmp di, si ;+1 position block of paddle
	jne terminateUpdateBXY
	
	cmp word[Ball_XV], 0
	jne conti3
	
	mov word[Ball_XV], 1
	mov ax, [Ball_YV];BYV = -BYV
	neg ax
	mov [Ball_YV], ax
	jmp terminateUpdateBXY
	
	conti3:
	cmp word [Ball_XV], 2
	je BXV2Case ;cant multiply 2 in this case
	cmp word [Ball_XV], -2
	je BXV2Case
	mov ax, [Ball_XV];BXV = 2BXV
	add ax, ax
	;neg ax
	mov [Ball_XV], ax
	mov ax, [Ball_YV];BYV = -BYV
	neg ax
	mov [Ball_YV], ax
	jmp terminateUpdateBXY
	
	
	terminateUpdateBXY:
		popa
		ret
	


MoveBall:
	push bp
	mov bp, sp
	pusha
	
	;update Ball_Pos on the bases of Ball_XV and Ball_YV
	
	BallXChange:
	cmp word [Ball_XV], 0
	je BallYChnage
	
	cmp word [Ball_XV], 1
	jne checkforX2
	
	add word [Ball_Pos], 2
	jmp BallYChnage
	
	checkforX2:
	cmp word [Ball_XV], 2
	jne checkforXNeg1
	
	add word [Ball_Pos], 4
	jmp BallYChnage
	
	
	checkforXNeg1:
	cmp word [Ball_XV], -1
	jne checkforXNeg2
	
	sub word [Ball_Pos], 2
	jmp BallYChnage
	
	
	checkforXNeg2:
	cmp word [Ball_XV], -2
	jne terminateMoveBall ; WrongBall_XV
	
	sub word [Ball_Pos], 4
	jmp BallYChnage
	
	;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	BallYChnage:
	cmp word [Ball_YV], 0
	je terminateMoveBall
	
	cmp word [Ball_YV], 1
	jne checkforYNeg1
	
	add word [Ball_Pos], 160
	jmp terminateMoveBall
	
	checkforYNeg1:
	cmp word [Ball_YV], -1
	jne terminateMoveBall; WrongBall_YV
	
	sub word [Ball_Pos], 160
	jmp terminateMoveBall
	
	
	
	terminateMoveBall:
		popa
		pop bp
		ret
		
checkWin:
	pusha
	push es
	
	push ds
	pop es
	mov di, BrickGrid
	
	xor ah, ah
	mov al, 1
	mov cx, 2000
	
	repne scasb
	cmp cx, 0
	jne terminateCheckWin
	
	;wins:
	call GameWinDisplay
	jmp exit
	
	
	terminateCheckWin:
	pop es
	popa
	ret
		
checkLost:
	pusha
	
	mov di, [Ball_Pos]
	mov si, [Paddle_Pos]
	cmp di, si
	jb terminateCheckLost
	call GameOverDisplay
	jmp exit
	
	terminateCheckLost:
	popa
	ret
	
EscapeMainLoop:
	pusha
	
	check_key:
    mov  ah, 01h
    int  16h
    jz   no_key_pressed      ; ZF=1 → no key, continue animation

	; read key (AL = ASCII, AH = scan code)
    mov  ah, 00h
    int  16h                 

    ; process it:
    cmp  al, 0x1B
    je exit
	
	no_key_pressed:
	popa
	ret
	
	
delay:
    push    cx
    push    dx

    mov     cx, 0x001F      ; (tune this)
	outer_loop:
		mov     dx, 0x1000       
		inner_loop:
			nop                 
			dec     dx
			jnz     inner_loop
			dec     cx
			jnz     outer_loop

    pop     dx
    pop     cx
    ret

start:

	xor  ax, ax 
	mov  es, ax             
	mov  ax, [es:9*4] 
	mov  [oldisr], ax       
	mov  ax, [es:9*4+2] 
	mov  [oldisr+2], ax     
	cli                     
	mov  word [es:9*4], kbisr
	mov  [es:9*4+2], cs     
	sti
	
	call makeBrickGridArray
	;call makeBrickGridArrayWithOneBrick
	call DrawBricks
	
	Main_Game_Loop:
	    call delay
		
		cmp word [GridUpdate], 1
		jne no_Grid_Update
		
		call DrawBricks
		mov word [GridUpdate], 0
		
		no_Grid_Update:
		;call MovePaddle
		call MakePaddle
		
		call UpdateBXY
		call RemoveBall
		call MoveBall
		call DrawBall
		
		call checkWin
		call checkLost
		call EscapeMainLoop
		jmp Main_Game_Loop
exit:
	mov ax, [oldisr]  
	mov bx, [oldisr+2]
	cli               
	mov [es:9*4], ax  
	mov [es:9*4+2], bx
	sti 

    mov ax, 0x4c00
    int 0x21
	
GameWinDisplay:
	pusha
    push es
    
    mov ax, 0xb800      ; video memory segment
    mov es, ax          ; point es to video memory
    
    ; Clear screen with black background
    mov ax, 0x0720      ; space character on black background
    mov cx, 2000        ; 80*25 characters
    xor di, di          ; start from top-left
    rep stosw           ; clear entire screen
    
    ; Calculate center position for "GAME OVER"
    ; Row: approximately row 12 (12*80*2 = 1920 bytes from start)
    ; Column: approximately column 36 (80-8)/2 = 36
    mov di, 1920 + 72   ; 12*160 + 36*2 = 1920 + 72
    
    ; Print "G" in red
    mov ah, 0x04        ; red on black
    mov al, 'G'
    mov [es:di], ax
    add di, 2
    
    ; Print "A" in light red  
    mov ah, 0x0C        ; light red on black
    mov al, 'A'
    mov [es:di], ax
    add di, 2
    
    ; Print "M" in yellow
    mov ah, 0x0E        ; yellow on black
    mov al, 'M'
    mov [es:di], ax
    add di, 2
    
    ; Print "E" in light green
    mov ah, 0x0A        ; light green on black
    mov al, 'E'
    mov [es:di], ax
    add di, 2
    
    ; Space between words
    mov ah, 0x07        ; gray on black
    mov al, ' '
    mov [es:di], ax
    add di, 2
    
    ; Print "O" in light blue
    mov ah, 0x09        ; light blue on black
    mov al, 'W'
    mov [es:di], ax
    add di, 2
    
    ; Print "V" in light magenta
    mov ah, 0x0D        ; light magenta on black
    mov al, 'O'
    mov [es:di], ax
    add di, 2
    
    ; Print "E" in cyan
    mov ah, 0x0B        ; cyan on black
    mov al, 'N'
    mov [es:di], ax
    add di, 2
    
    ; Print "R" in white
    mov ah, 0x0F        ; white on black
    mov al, '!'
    mov [es:di], ax
    
    ; Draw a border around the text
    mov di, 1760        ; row 11
    mov cx, 80          ; entire row
    mov ah, 0x17        ; white on blue
    mov al, 0xC4        ; horizontal line character
    drawTopBorder:
        mov [es:di], ax
        add di, 2
        loop drawTopBorder
        
        mov di, 2080        ; row 13
        mov cx, 80          ; entire row
    drawBottomBorder:
        mov [es:di], ax
        add di, 2
        loop drawBottomBorder
        
        ; Add some delay for effect
        mov cx, 0x0F        ; delay counter
    delayLoop:
        push cx
        mov cx, 0xFFFF
    innerDelay:
        loop innerDelay
        pop cx
        loop delayLoop
    
    pop es
    popa
    ret

    
GameOverDisplay:
    pusha
    push es
    
    mov ax, 0xb800      ; video memory segment
    mov es, ax          ; point es to video memory
    
    ; Clear screen with black background
    mov ax, 0x0720      ; space character on black background
    mov cx, 2000        ; 80*25 characters
    xor di, di          ; start from top-left
    rep stosw           ; clear entire screen
    
    ; Calculate center position for "GAME OVER"
    ; Row: approximately row 12 (12*80*2 = 1920 bytes from start)
    ; Column: approximately column 36 (80-8)/2 = 36
    mov di, 1920 + 72   ; 12*160 + 36*2 = 1920 + 72
    
    ; Print "G" in red
    mov ah, 0x04        ; red on black
    mov al, 'G'
    mov [es:di], ax
    add di, 2
    
    ; Print "A" in light red  
    mov ah, 0x0C        ; light red on black
    mov al, 'A'
    mov [es:di], ax
    add di, 2
    
    ; Print "M" in yellow
    mov ah, 0x0E        ; yellow on black
    mov al, 'M'
    mov [es:di], ax
    add di, 2
    
    ; Print "E" in light green
    mov ah, 0x0A        ; light green on black
    mov al, 'E'
    mov [es:di], ax
    add di, 2
    
    ; Space between words
    mov ah, 0x07        ; gray on black
    mov al, ' '
    mov [es:di], ax
    add di, 2
    
    ; Print "O" in light blue
    mov ah, 0x09        ; light blue on black
    mov al, 'O'
    mov [es:di], ax
    add di, 2
    
    ; Print "V" in light magenta
    mov ah, 0x0D        ; light magenta on black
    mov al, 'V'
    mov [es:di], ax
    add di, 2
    
    ; Print "E" in cyan
    mov ah, 0x0B        ; cyan on black
    mov al, 'E'
    mov [es:di], ax
    add di, 2
    
    ; Print "R" in white
    mov ah, 0x0F        ; white on black
    mov al, 'R'
    mov [es:di], ax
    
    ; Draw a border around the text
    mov di, 1760        ; row 11
    mov cx, 80          ; entire row
    mov ah, 0x17        ; white on blue
    mov al, 0xC4        ; horizontal line character
    drawTopBorder1:
        mov [es:di], ax
        add di, 2
        loop drawTopBorder1
        
        mov di, 2080        ; row 13
        mov cx, 80          ; entire row
    drawBottomBorder1:
        mov [es:di], ax
        add di, 2
        loop drawBottomBorder1
        
        ; Add some delay for effect
        mov cx, 0x0F        ; delay counter
    delayLoop1:
        push cx
        mov cx, 0xFFFF
    innerDelay1:
        loop innerDelay1
        pop cx
        loop delayLoop1
    
    pop es
    popa
    ret
	
; AoA students, I hope you’ve started your projects. I’d like to share a few tips related to the project:
; Please maintain your code on GitHub. Code crashes are pretty common in assembly language, and without version control, there’s no way to recover previous versions. Instead of saving files as v1, v2, etc., just use GitHub.
; Use characters like 0xB1, 0xB2, and 0xDC — they look really cool in DOSBox.
; Do NOT plagiarise. No matter how hard it is to code, don’t look for shortcuts. Focus on learning.
; Instead of trying to get the whole code running at once, focus on testing and debugging small components using print statements.
; There’s no limit to creativity! Check out https://www.asciiart.eu/ and try to integrate some ASCII art into your project



