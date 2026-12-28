; =============================================================================
; pong.asm - Pong Win32 GDI, double buffering
; Copyright : PetiK (c) 2026
;
; Compilation (TASM 5) :
;   build.bat
; =============================================================================

.386
.model flat, stdcall
locals @@

; -----------------------------------------------------------------------------
; Constantes Win32
; -----------------------------------------------------------------------------
NULL                equ 0
FALSE               equ 0
TRUE                equ 1
SW_SHOWNORMAL       equ 1
CW_USEDEFAULT       equ 80000000h

CS_HREDRAW          equ 0002h
CS_VREDRAW          equ 0001h

IDC_ARROW           equ 32512
IDI_APPLICATION     equ 32512

WS_OVERLAPPED       equ 00000000h
WS_CAPTION          equ 00C00000h
WS_SYSMENU          equ 00080000h
WS_MINIMIZEBOX      equ 00020000h
WS_VISIBLE          equ 10000000h
WIN_STYLE           equ WS_OVERLAPPED or WS_CAPTION or WS_SYSMENU or WS_MINIMIZEBOX or WS_VISIBLE

WM_DESTROY          equ 0002h
WM_PAINT            equ 000Fh
WM_CLOSE            equ 0010h
WM_ERASEBKGND       equ 0014h
WM_KEYDOWN          equ 0100h
WM_TIMER            equ 0113h

VK_ESCAPE           equ 1Bh
VK_SPACE            equ 20h
VK_UP               equ 26h
VK_DOWN             equ 28h
VK_Z                equ 5Ah
VK_S                equ 53h

TRANSPARENT         equ 1
SRCCOPY             equ 00CC0020h
FW_BOLD             equ 700
DEFAULT_CHARSET     equ 1
OUT_DEFAULT_PRECIS  equ 0
CLIP_DEFAULT_PRECIS equ 0
DEFAULT_QUALITY     equ 0
DEFAULT_PITCH       equ 0
FF_SWISS            equ 20h

TA_LEFT             equ 0
TA_CENTER           equ 6
TA_TOP              equ 0
TA_BASELINE         equ 24
PS_SOLID            equ 0
NULL_PEN            equ 8

; -----------------------------------------------------------------------------
; Constantes du jeu
; -----------------------------------------------------------------------------
CLIENT_W            equ 640
CLIENT_H            equ 400
HUD_H               equ 40

PADDLE_W            equ 12
PADDLE_H            equ 80
PADDLE_MARGIN       equ 24
PADDLE_LX           equ PADDLE_MARGIN
PADDLE_RX           equ CLIENT_W - PADDLE_MARGIN - PADDLE_W
BALL_D              equ 14
BALL_R              equ BALL_D / 2

MIN_BALL_VX         equ 5
MAX_BALL_VX         equ 14
BASE_BALL_VX        equ 6
PADDLE_SPEED        equ 7
COUNT_TICKS         equ 40

WIN_SCORE           equ 11
TIMER_ID            equ 1
TIMER_MS            equ 16

ST_READY            equ 0
ST_PLAY             equ 1
ST_PAUSE            equ 2
ST_POINT            equ 3
ST_WIN              equ 4
ST_MENU             equ 5
ST_DIFF             equ 6
ST_COUNT            equ 7

MODE_AI             equ 0
MODE_2P             equ 1

DIFF_EASY           equ 0
DIFF_NORMAL         equ 1
DIFF_HARD           equ 2

VK_1                equ 31h
VK_2                equ 32h
VK_3                equ 33h
VK_NUMPAD1          equ 61h
VK_NUMPAD2          equ 62h
VK_NUMPAD3          equ 63h

SND_ASYNC           equ 1
SND_NODEFAULT       equ 2
SND_MEMORY          equ 4
SND_FLAGS           equ SND_ASYNC or SND_NODEFAULT or SND_MEMORY

WAV_RATE            equ 11025
WAVE_MAPPER         equ -1
CALLBACK_NULL       equ 0
WHDR_DONE           equ 1
WHDR_PREPARED       equ 2
WAVEHDR_SIZE        equ 32

WIN_NONE            equ 0
WIN_LEFT            equ 1
WIN_RIGHT           equ 2

; COLORREF = 00BBGGRR
COL_BG              equ 000A0806h
COL_HUD             equ 0014100Ch
COL_LINE            equ 002C4838h
COL_PADDLE          equ 00E8F0DCh
COL_BALL            equ 00FFFFFFh
COL_TEXT            equ 00D0E8C8h
COL_MUTED           equ 0088A070h
COL_ACCENT          equ 0040E0FFh

; -----------------------------------------------------------------------------
; Importations Win32
; -----------------------------------------------------------------------------
extrn GetModuleHandleA:PROC
extrn ExitProcess:PROC
extrn RegisterClassA:PROC
extrn CreateWindowExA:PROC
extrn ShowWindow:PROC
extrn UpdateWindow:PROC
extrn GetMessageA:PROC
extrn TranslateMessage:PROC
extrn DispatchMessageA:PROC
extrn DefWindowProcA:PROC
extrn PostQuitMessage:PROC
extrn DestroyWindow:PROC
extrn LoadCursorA:PROC
extrn LoadIconA:PROC
extrn AdjustWindowRect:PROC
extrn BeginPaint:PROC
extrn EndPaint:PROC
extrn InvalidateRect:PROC
extrn SetTimer:PROC
extrn KillTimer:PROC
extrn GetTickCount:PROC
extrn GetAsyncKeyState:PROC

extrn CreateCompatibleDC:PROC
extrn CreateCompatibleBitmap:PROC
extrn SelectObject:PROC
extrn DeleteObject:PROC
extrn DeleteDC:PROC
extrn BitBlt:PROC
extrn CreateSolidBrush:PROC
extrn FillRect:PROC
extrn Rectangle:PROC
extrn Ellipse:PROC
extrn SetBkMode:PROC
extrn SetTextColor:PROC
extrn SetTextAlign:PROC
extrn TextOutA:PROC
extrn CreateFontA:PROC
extrn GetStockObject:PROC
extrn waveOutOpen:PROC
extrn waveOutClose:PROC
extrn waveOutPrepareHeader:PROC
extrn waveOutUnprepareHeader:PROC
extrn waveOutWrite:PROC
extrn waveOutReset:PROC

; -----------------------------------------------------------------------------
; Structures
; -----------------------------------------------------------------------------
WNDCLASSA struc
    wc_style         dd ?
    wc_lpfnWndProc   dd ?
    wc_cbClsExtra    dd ?
    wc_cbWndExtra    dd ?
    wc_hInstance     dd ?
    wc_hIcon         dd ?
    wc_hCursor       dd ?
    wc_hbrBackground dd ?
    wc_lpszMenuName  dd ?
    wc_lpszClassName dd ?
WNDCLASSA ends

MSG struc
    msg_hwnd         dd ?
    msg_message      dd ?
    msg_wParam       dd ?
    msg_lParam       dd ?
    msg_time         dd ?
    msg_pt_x         dd ?
    msg_pt_y         dd ?
MSG ends

RECT struc
    rc_left          dd ?
    rc_top           dd ?
    rc_right         dd ?
    rc_bottom        dd ?
RECT ends

PAINTSTRUCT struc
    ps_hdc           dd ?
    ps_fErase        dd ?
    ps_rcPaint       RECT <>
    ps_fRestore      dd ?
    ps_fIncUpdate    dd ?
    ps_rgbReserved   db 32 dup (?)
PAINTSTRUCT ends

WAVEFORMATEX struc
    wf_wFormatTag      dw ?
    wf_nChannels       dw ?
    wf_nSamplesPerSec  dd ?
    wf_nAvgBytesPerSec dd ?
    wf_nBlockAlign     dw ?
    wf_wBitsPerSample  dw ?
    wf_cbSize          dw ?
WAVEFORMATEX ends

WAVEHDR struc
    wh_lpData          dd ?
    wh_dwBufferLength  dd ?
    wh_dwBytesRecorded dd ?
    wh_dwUser          dd ?
    wh_dwFlags         dd ?
    wh_dwLoops         dd ?
    wh_lpNext          dd ?
    wh_reserved        dd ?
WAVEHDR ends

; -----------------------------------------------------------------------------
; Donnees
; -----------------------------------------------------------------------------
.data
szClassName     db "PongTasmClass", 0
szWindowTitle   db "Pong (TASM 5)", 0
szFontName      db "Arial", 0

szReady         db "ESPACE pour servir", 0
szPaused        db "PAUSE", 0
szPoint         db "BUT  -  ESPACE pour servir", 0
szWinLeft       db "JOUEUR GAUCHE GAGNE  -  ESPACE", 0
szWinRight      db "JOUEUR DROITE GAGNE  -  ESPACE", 0
szWinYou        db "VOUS GAGNEZ  -  ESPACE", 0
szWinCPU        db "L'ORDINATEUR GAGNE  -  ESPACE", 0
szMenuTitle     db "CHOISISSEZ LE MODE", 0
szMenuAI        db "1  -  contre l'ordinateur", 0
szMenu2P        db "2  -  deux joueurs", 0
szDiffTitle     db "DIFFICULTE", 0
szDiffEasy      db "1  -  facile", 0
szDiffNormal    db "2  -  normal", 0
szDiffHard      db "3  -  difficile", 0
szHelp2P        db "Z / S    fleches    P pause    M son    Echap menu", 0
szHelpAI        db "fleches haut / bas    P pause    M son    Echap menu", 0
szMute          db "SON COUPE", 0
szHelpMenu      db "1 ou 2 pour choisir    Echap quitter", 0
szHelpDiff      db "1 2 ou 3 pour choisir    Echap retour", 0
szCopy          db "PetiK (c) 2026", 0
szDash          db " - ", 0

.data?
hInstance       dd ?
hWndMain        dd ?
hFontHud        dd ?
hFontBig        dd ?
hFontSmall      dd ?
hFontHuge       dd ?
hBrushBg        dd ?
hBrushHud       dd ?
hBrushLine      dd ?
hBrushPaddle    dd ?
hBrushBall      dd ?
hPenNull        dd ?
hWaveOut        dd ?
waveReady       dd ?

wc              WNDCLASSA <>
msg             MSG <>
ps              PAINTSTRUCT <>
rcWnd           RECT <>
rcFill          RECT <>

rngSeed         dd ?
gameState       dd ?
gameMode        dd ?
aiDiff          dd ?
aiSpeed         dd ?
aiDead          dd ?
countLeft       dd ?
countTicks      dd ?
soundMuted      dd ?
scoreL          dd ?
scoreR          dd ?
winner          dd ?
paddleLY        dd ?
paddleRY        dd ?
ballX           dd ?
ballY           dd ?
ballVX          dd ?
ballVY          dd ?
serveToRight    dd ?

gMemDC          dd ?
gMemBmp         dd ?
gOldBmp         dd ?
gOldFont        dd ?

szNumBuf        db 16 dup (?)
szRevBuf        db 16 dup (?)
szScoreBuf      db 64 dup (?)

wavPad          db 1024 dup (?)
wavWall         db 1024 dup (?)
wavGoal         db 2048 dup (?)
waveFmt         WAVEFORMATEX <>
waveHdr         WAVEHDR <>

; -----------------------------------------------------------------------------
; Code
; -----------------------------------------------------------------------------
.code

; -----------------------------------------------------------------------------
; WriteWavHdr : ESI = buffer, ECX = taille des samples
; -----------------------------------------------------------------------------
WriteWavHdr proc
    mov  dword ptr [esi], 46464952h
    mov  eax, ecx
    add  eax, 36
    mov  [esi+4], eax
    mov  dword ptr [esi+8], 45564157h
    mov  dword ptr [esi+12], 20746D66h
    mov  dword ptr [esi+16], 16
    mov  word ptr [esi+20], 1
    mov  word ptr [esi+22], 1
    mov  dword ptr [esi+24], WAV_RATE
    mov  dword ptr [esi+28], WAV_RATE
    mov  word ptr [esi+32], 1
    mov  word ptr [esi+34], 8
    mov  dword ptr [esi+36], 61746164h
    mov  [esi+40], ecx
    ret
WriteWavHdr endp

; -----------------------------------------------------------------------------
; FillTone : EDI = samples, ECX = nombre, EBX = demi-periode
; -----------------------------------------------------------------------------
FillTone proc
    push esi
    xor  esi, esi
@@lp:
    mov  eax, esi
    xor  edx, edx
    div  ebx
    and  eax, 1
    mov  al, 0B0h
    jz   @@v
    mov  al, 50h
@@v:
    mov  [edi], al
    inc  edi
    inc  esi
    dec  ecx
    jnz  @@lp
    pop  esi
    ret
FillTone endp

; -----------------------------------------------------------------------------
; MakeSound : ESI = buffer, ECX = samples, EBX = demi-periode
; -----------------------------------------------------------------------------
MakeSound proc
    push ecx
    push ebx
    call WriteWavHdr
    pop  ebx
    pop  ecx
    lea  edi, [esi+44]
    call FillTone
    ret
MakeSound endp

; -----------------------------------------------------------------------------
; InitSounds
; -----------------------------------------------------------------------------
InitSounds proc
    lea  esi, wavPad
    mov  ecx, 640
    mov  ebx, 6
    call MakeSound
    lea  esi, wavWall
    mov  ecx, 420
    mov  ebx, 12
    call MakeSound
    lea  esi, wavGoal
    mov  ecx, 1400
    mov  ebx, 18
    call MakeSound
    ret
InitSounds endp

; -----------------------------------------------------------------------------
; InitAudio : ouvre la sortie wave une seule fois, lecture asynchrone
; -----------------------------------------------------------------------------
InitAudio proc
    mov  waveReady, 0
    mov  hWaveOut, 0
    mov  waveFmt.wf_wFormatTag, 1
    mov  waveFmt.wf_nChannels, 1
    mov  waveFmt.wf_nSamplesPerSec, WAV_RATE
    mov  waveFmt.wf_nAvgBytesPerSec, WAV_RATE
    mov  waveFmt.wf_nBlockAlign, 1
    mov  waveFmt.wf_wBitsPerSample, 8
    mov  waveFmt.wf_cbSize, 0

    push CALLBACK_NULL
    push 0
    push 0
    push offset waveFmt
    push WAVE_MAPPER
    push offset hWaveOut
    call waveOutOpen
    test eax, eax
    jnz  @@out
    mov  waveReady, 1
@@out:
    ret
InitAudio endp

; -----------------------------------------------------------------------------
; CloseAudio
; -----------------------------------------------------------------------------
CloseAudio proc
    cmp  waveReady, 0
    je   @@out
    push hWaveOut
    call waveOutReset
    mov  eax, waveHdr.wh_dwFlags
    test eax, WHDR_PREPARED
    jz   @@close
    push WAVEHDR_SIZE
    push offset waveHdr
    push hWaveOut
    call waveOutUnprepareHeader
@@close:
    push hWaveOut
    call waveOutClose
    mov  waveReady, 0
@@out:
    ret
CloseAudio endp

; -----------------------------------------------------------------------------
; PlaySfx : pWav = buffer WAV en memoire
; waveOutWrite rend la main tout de suite, sans bloquer l'affichage
; -----------------------------------------------------------------------------
PlaySfx proc pWav:DWORD
    push ebx
    push esi

    cmp  waveReady, 0
    je   @@out
    cmp  soundMuted, 0
    jne  @@out

    mov  eax, waveHdr.wh_dwFlags
    test eax, WHDR_PREPARED
    jz   @@prep
    test eax, WHDR_DONE
    jnz  @@unprep
    push hWaveOut
    call waveOutReset
@@unprep:
    push WAVEHDR_SIZE
    push offset waveHdr
    push hWaveOut
    call waveOutUnprepareHeader

@@prep:
    mov  esi, pWav
    lea  eax, [esi+44]
    mov  waveHdr.wh_lpData, eax
    mov  eax, [esi+40]
    mov  waveHdr.wh_dwBufferLength, eax
    mov  waveHdr.wh_dwBytesRecorded, 0
    mov  waveHdr.wh_dwUser, 0
    mov  waveHdr.wh_dwFlags, 0
    mov  waveHdr.wh_dwLoops, 0
    mov  waveHdr.wh_lpNext, 0
    mov  waveHdr.wh_reserved, 0

    push WAVEHDR_SIZE
    push offset waveHdr
    push hWaveOut
    call waveOutPrepareHeader
    test eax, eax
    jnz  @@out
    push WAVEHDR_SIZE
    push offset waveHdr
    push hWaveOut
    call waveOutWrite

@@out:
    pop  esi
    pop  ebx
    ret
PlaySfx endp

; -----------------------------------------------------------------------------
; Rand : EAX = 0..32767
; -----------------------------------------------------------------------------
Rand proc
    mov  eax, rngSeed
    imul eax, 1103515245
    add  eax, 12345
    mov  rngSeed, eax
    shr  eax, 16
    and  eax, 7FFFh
    ret
Rand endp

; -----------------------------------------------------------------------------
; IntToStr : EAX = valeur, EDI = buffer -> ECX = longueur
; -----------------------------------------------------------------------------
IntToStr proc
    push ebx
    push edx
    push esi
    mov  ebx, 10
    lea  esi, szRevBuf+15
    mov  byte ptr [esi], 0
    xor  ecx, ecx
    test eax, eax
    jnz  @@dig
    dec  esi
    mov  byte ptr [esi], '0'
    mov  ecx, 1
    jmp  @@cpy
@@dig:
    xor  edx, edx
    div  ebx
    add  dl, '0'
    dec  esi
    mov  [esi], dl
    inc  ecx
    test eax, eax
    jnz  @@dig
@@cpy:
    mov  edx, ecx
    mov  ebx, edi
@@cp:
    mov  al, [esi]
    mov  [ebx], al
    inc  esi
    inc  ebx
    dec  edx
    jnz  @@cp
    mov  byte ptr [ebx], 0
    pop  esi
    pop  edx
    pop  ebx
    ret
IntToStr endp

; -----------------------------------------------------------------------------
; StrCat : ESI = src, EDI = debut dest (on cherche le 0)
; -----------------------------------------------------------------------------
StrCat proc
    push eax
@@f:
    cmp  byte ptr [edi], 0
    je   @@c
    inc  edi
    jmp  @@f
@@c:
    mov  al, [esi]
    mov  [edi], al
    inc  esi
    inc  edi
    test al, al
    jnz  @@c
    dec  edi
    pop  eax
    ret
StrCat endp

; -----------------------------------------------------------------------------
; KeyDown : vk -> ZF si touche enfoncee
; -----------------------------------------------------------------------------
KeyDown proc vk:DWORD
    push vk
    call GetAsyncKeyState
    test ax, 8000h
    ret
KeyDown endp

; -----------------------------------------------------------------------------
; ClampPaddleY : EAX = Y propose -> EAX = Y borne
; -----------------------------------------------------------------------------
ClampPaddleY proc
    cmp  eax, HUD_H
    jge  @@ok1
    mov  eax, HUD_H
@@ok1:
    mov  ecx, CLIENT_H
    sub  ecx, PADDLE_H
    cmp  eax, ecx
    jle  @@ok2
    mov  eax, ecx
@@ok2:
    ret
ClampPaddleY endp

; -----------------------------------------------------------------------------
; MovePaddles
; -----------------------------------------------------------------------------
MovePaddles proc
    push ebx

    cmp  gameState, ST_PLAY
    je   @@move
    cmp  gameState, ST_POINT
    je   @@move
    cmp  gameState, ST_READY
    je   @@move
    cmp  gameState, ST_COUNT
    je   @@move
    jmp  @@out

@@move:
    cmp  gameMode, MODE_AI
    je   @@solo

    push VK_Z
    call KeyDown
    jz   @@zl
    mov  eax, paddleLY
    sub  eax, PADDLE_SPEED
    call ClampPaddleY
    mov  paddleLY, eax
@@zl:
    push VK_S
    call KeyDown
    jz   @@zs
    mov  eax, paddleLY
    add  eax, PADDLE_SPEED
    call ClampPaddleY
    mov  paddleLY, eax
@@zs:
    push VK_UP
    call KeyDown
    jz   @@zu
    mov  eax, paddleRY
    sub  eax, PADDLE_SPEED
    call ClampPaddleY
    mov  paddleRY, eax
@@zu:
    push VK_DOWN
    call KeyDown
    jz   @@zd
    mov  eax, paddleRY
    add  eax, PADDLE_SPEED
    call ClampPaddleY
    mov  paddleRY, eax
@@zd:
    jmp  @@out

@@solo:
    push VK_UP
    call KeyDown
    jz   @@su
    mov  eax, paddleLY
    sub  eax, PADDLE_SPEED
    call ClampPaddleY
    mov  paddleLY, eax
@@su:
    push VK_DOWN
    call KeyDown
    jz   @@sd
    mov  eax, paddleLY
    add  eax, PADDLE_SPEED
    call ClampPaddleY
    mov  paddleLY, eax
@@sd:
    call MoveAI

@@out:
    pop  ebx
    ret
MovePaddles endp

; -----------------------------------------------------------------------------
; MoveAI : la raquette droite suit la balle, un peu plus lentement
; -----------------------------------------------------------------------------
MoveAI proc
    push ebx
    push ecx
    push edx

    cmp  aiDiff, DIFF_EASY
    jne  @@react
    call Rand
    and  eax, 15
    jz   @@done

@@react:
    cmp  aiDiff, DIFF_HARD
    je   @@hard
    mov  eax, ballVX
    test eax, eax
    jle  @@home
    cmp  aiDiff, DIFF_EASY
    jne  @@track
    mov  eax, ballX
    cmp  eax, CLIENT_W / 2
    jl   @@home
@@track:
    mov  eax, ballY
    add  eax, BALL_R
    jmp  @@seek

@@hard:
    mov  eax, ballY
    add  eax, BALL_R
    mov  edx, ballVY
    imul edx, 6
    add  eax, edx
    cmp  eax, HUD_H
    jge  @@h1
    mov  eax, HUD_H
@@h1:
    cmp  eax, CLIENT_H
    jle  @@seek
    mov  eax, CLIENT_H
    jmp  @@seek

@@home:
    mov  eax, HUD_H
    add  eax, CLIENT_H
    shr  eax, 1
@@seek:
    mov  ecx, paddleRY
    add  ecx, PADDLE_H / 2
    sub  eax, ecx

    cmp  eax, aiDead
    jg   @@down
    mov  edx, aiDead
    neg  edx
    cmp  eax, edx
    jl   @@up
    jmp  @@done

@@down:
    mov  ebx, aiSpeed
    cmp  eax, ebx
    jge  @@dstep
    mov  ebx, eax
@@dstep:
    mov  eax, paddleRY
    add  eax, ebx
    call ClampPaddleY
    mov  paddleRY, eax
    jmp  @@done

@@up:
    neg  eax
    mov  ebx, aiSpeed
    cmp  eax, ebx
    jge  @@ustep
    mov  ebx, eax
@@ustep:
    mov  eax, paddleRY
    sub  eax, ebx
    call ClampPaddleY
    mov  paddleRY, eax

@@done:
    pop  edx
    pop  ecx
    pop  ebx
    ret
MoveAI endp

; -----------------------------------------------------------------------------
; SetDifficulty : EAX = DIFF_EASY / NORMAL / HARD
; -----------------------------------------------------------------------------
SetDifficulty proc
    mov  aiDiff, eax
    cmp  eax, DIFF_EASY
    je   @@easy
    cmp  eax, DIFF_HARD
    je   @@hard
    mov  aiSpeed, 5
    mov  aiDead, 6
    ret
@@easy:
    mov  aiSpeed, 3
    mov  aiDead, 14
    ret
@@hard:
    mov  aiSpeed, 7
    mov  aiDead, 2
    ret
SetDifficulty endp

; -----------------------------------------------------------------------------
; ResetBallCenter
; -----------------------------------------------------------------------------
ResetBallCenter proc
    mov  eax, CLIENT_W / 2
    sub  eax, BALL_R
    mov  ballX, eax
    mov  eax, CLIENT_H / 2
    sub  eax, BALL_R
    mov  ballY, eax
    mov  ballVX, 0
    mov  ballVY, 0
    ret
ResetBallCenter endp

; -----------------------------------------------------------------------------
; ServeBall : lance la balle (serveToRight doit etre fixe)
; -----------------------------------------------------------------------------
ServeBall proc
    push ebx
    call ResetBallCenter
    mov  eax, serveToRight
    test eax, eax
    jz   @@left
    mov  eax, BASE_BALL_VX
    jmp  @@spd
@@left:
    mov  eax, BASE_BALL_VX
    neg  eax
@@spd:
    mov  ballVX, eax
    call Rand
    and  eax, 7
    sub  eax, 3
    mov  ballVY, eax
    mov  gameState, ST_PLAY
    pop  ebx
    ret
ServeBall endp

; -----------------------------------------------------------------------------
; StartCountdown : 3, 2, 1 puis service
; -----------------------------------------------------------------------------
StartCountdown proc
    call ResetBallCenter
    mov  countLeft, 3
    mov  countTicks, COUNT_TICKS
    mov  gameState, ST_COUNT
    ret
StartCountdown endp

; -----------------------------------------------------------------------------
; TickCount
; -----------------------------------------------------------------------------
TickCount proc
    cmp  gameState, ST_COUNT
    jne  @@out
    dec  countTicks
    jnz  @@out
    dec  countLeft
    jz   @@go
    mov  countTicks, COUNT_TICKS
    jmp  @@out
@@go:
    call ServeBall
@@out:
    ret
TickCount endp

; -----------------------------------------------------------------------------
; StartNewMatch
; -----------------------------------------------------------------------------
StartNewMatch proc
    mov  scoreL, 0
    mov  scoreR, 0
    mov  winner, WIN_NONE
    mov  eax, HUD_H + (CLIENT_H - HUD_H - PADDLE_H) / 2
    mov  paddleLY, eax
    mov  paddleRY, eax
    mov  serveToRight, 1
    call ResetBallCenter
    mov  gameState, ST_READY
    ret
StartNewMatch endp

; -----------------------------------------------------------------------------
; ShowMenu
; -----------------------------------------------------------------------------
ShowMenu proc
    call StartNewMatch
    mov  gameState, ST_MENU
    ret
ShowMenu endp

; -----------------------------------------------------------------------------
; ShowDiff
; -----------------------------------------------------------------------------
ShowDiff proc
    call StartNewMatch
    mov  gameMode, MODE_AI
    mov  gameState, ST_DIFF
    ret
ShowDiff endp

; -----------------------------------------------------------------------------
; ScorePoint : EAX = WIN_LEFT ou WIN_RIGHT
; -----------------------------------------------------------------------------
ScorePoint proc
    push eax
    cmp  eax, WIN_LEFT
    jne  @@r
    inc  scoreL
    mov  serveToRight, 1
    jmp  @@chk
@@r:
    inc  scoreR
    mov  serveToRight, 0
@@chk:
    pop  eax
    mov  eax, scoreL
    cmp  eax, WIN_SCORE
    jge  @@wl
    mov  eax, scoreR
    cmp  eax, WIN_SCORE
    jge  @@wr
    mov  gameState, ST_POINT
    call ResetBallCenter
    push offset wavGoal
    call PlaySfx
    ret
@@wl:
    mov  winner, WIN_LEFT
    mov  gameState, ST_WIN
    push offset wavGoal
    call PlaySfx
    ret
@@wr:
    mov  winner, WIN_RIGHT
    mov  gameState, ST_WIN
    push offset wavGoal
    call PlaySfx
    ret
ScorePoint endp

; -----------------------------------------------------------------------------
; BouncePaddle : side = 1 gauche, 0 droite
; Apres inversion, ballVX doit repartir du bon cote : le clamp porte
; sur la valeur absolue, puis le signe est retabli.
; -----------------------------------------------------------------------------
BouncePaddle proc side:DWORD
    push eax
    push ebx
    push ecx
    push edx

    mov  ebx, side
    test ebx, ebx
    jz   @@right

    mov  eax, PADDLE_LX
    add  eax, PADDLE_W
    mov  ballX, eax
    mov  eax, ballVX
    test eax, eax
    jns  @@vx1abs
    neg  eax
@@vx1abs:
    cmp  eax, MAX_BALL_VX
    jle  @@vx1
    mov  eax, MAX_BALL_VX
@@vx1:
    cmp  eax, MIN_BALL_VX
    jge  @@vx1b
    mov  eax, MIN_BALL_VX
@@vx1b:
    mov  ballVX, eax
    mov  eax, paddleLY
    jmp  @@spin

@@right:
    mov  eax, PADDLE_RX
    sub  eax, BALL_D
    mov  ballX, eax
    mov  eax, ballVX
    test eax, eax
    jns  @@vx2abs
    neg  eax
@@vx2abs:
    cmp  eax, MAX_BALL_VX
    jle  @@vx2
    mov  eax, MAX_BALL_VX
@@vx2:
    cmp  eax, MIN_BALL_VX
    jge  @@vx2b
    mov  eax, MIN_BALL_VX
@@vx2b:
    neg  eax
    mov  ballVX, eax
    mov  eax, paddleRY

@@spin:
    add  eax, PADDLE_H / 2
    mov  edx, ballY
    add  edx, BALL_R
    sub  edx, eax
    sar  edx, 2
    add  ballVY, edx

    mov  eax, ballVY
    cmp  eax, 8
    jle  @@vyc
    mov  ballVY, 8
@@vyc:
    mov  eax, ballVY
    cmp  eax, -8
    jge  @@snd
    mov  ballVY, -8

@@snd:
    push offset wavPad
    call PlaySfx

@@out:
    pop  edx
    pop  ecx
    pop  ebx
    pop  eax
    ret
BouncePaddle endp

; -----------------------------------------------------------------------------
; TickBall
; -----------------------------------------------------------------------------
TickBall proc
    push eax
    push ebx
    push ecx
    push edx

    cmp  gameState, ST_PLAY
    jne  @@out
    mov  eax, ballVX
    or   eax, ballVY
    jz   @@out

    mov  eax, ballX
    add  eax, ballVX
    mov  ballX, eax
    mov  eax, ballY
    add  eax, ballVY
    mov  ballY, eax

    ; Murs haut / bas : on n'inverse VY que si la balle rentre dans le mur
    mov  eax, ballY
    cmp  eax, HUD_H
    jg   @@not_top
    mov  ballY, HUD_H
    mov  eax, ballVY
    test eax, eax
    jns  @@not_top
    neg  eax
    mov  ballVY, eax
    push offset wavWall
    call PlaySfx
@@not_top:
    mov  eax, ballY
    add  eax, BALL_D
    cmp  eax, CLIENT_H
    jl   @@not_bot
    mov  eax, CLIENT_H
    sub  eax, BALL_D
    mov  ballY, eax
    mov  eax, ballVY
    test eax, eax
    js   @@not_bot
    neg  eax
    mov  ballVY, eax
    push offset wavWall
    call PlaySfx

@@not_bot:
    ; Raquette gauche : contact sur la face droite (PADDLE_LX + PADDLE_W)
    mov  eax, ballVX
    test eax, eax
    jns  @@chk_right_pad
    mov  eax, ballX
    cmp  eax, PADDLE_LX + PADDLE_W
    jg   @@goals
    mov  eax, ballX
    add  eax, BALL_D
    cmp  eax, PADDLE_LX
    jle  @@goals
    mov  eax, ballY
    add  eax, BALL_D
    cmp  eax, paddleLY
    jle  @@goals
    mov  eax, ballY
    mov  ecx, paddleLY
    add  ecx, PADDLE_H
    cmp  eax, ecx
    jge  @@goals
    push 1
    call BouncePaddle
    jmp  @@out

    ; Raquette droite : contact sur la face gauche (PADDLE_RX)
@@chk_right_pad:
    mov  eax, ballVX
    test eax, eax
    js   @@goals
    mov  eax, ballX
    add  eax, BALL_D
    cmp  eax, PADDLE_RX
    jl   @@goals
    mov  eax, ballX
    cmp  eax, PADDLE_RX + PADDLE_W
    jge  @@goals
    mov  eax, ballY
    add  eax, BALL_D
    cmp  eax, paddleRY
    jle  @@goals
    mov  eax, ballY
    mov  ecx, paddleRY
    add  ecx, PADDLE_H
    cmp  eax, ecx
    jge  @@goals
    push 0
    call BouncePaddle
    jmp  @@out

@@goals:
    mov  eax, ballX
    cmp  eax, 0
    jge  @@goal_l_chk
    mov  eax, WIN_RIGHT
    call ScorePoint
    jmp  @@out
@@goal_l_chk:
    mov  eax, ballX
    cmp  eax, CLIENT_W - BALL_D
    jle  @@out
    mov  eax, WIN_LEFT
    call ScorePoint

@@out:
    pop  edx
    pop  ecx
    pop  ebx
    pop  eax
    ret
TickBall endp

; -----------------------------------------------------------------------------
; TickGame
; -----------------------------------------------------------------------------
TickGame proc
    call MovePaddles
    call TickCount
    call TickBall
    ret
TickGame endp

; -----------------------------------------------------------------------------
; DrawScene
; -----------------------------------------------------------------------------
DrawScene proc hdc:DWORD
    push ebx
    push esi
    push edi

    push hdc
    call CreateCompatibleDC
    mov  gMemDC, eax

    push CLIENT_H
    push CLIENT_W
    push hdc
    call CreateCompatibleBitmap
    mov  gMemBmp, eax

    push gMemBmp
    push gMemDC
    call SelectObject
    mov  gOldBmp, eax

    mov  rcFill.rc_left, 0
    mov  rcFill.rc_top, 0
    mov  rcFill.rc_right, CLIENT_W
    mov  rcFill.rc_bottom, CLIENT_H
    push hBrushBg
    push offset rcFill
    push gMemDC
    call FillRect

    mov  rcFill.rc_bottom, HUD_H
    push hBrushHud
    push offset rcFill
    push gMemDC
    call FillRect

    ; Ligne centrale en pointilles
    mov  esi, HUD_H + 8
@@dash:
    mov  eax, CLIENT_W/2 - 2
    mov  rcFill.rc_left, eax
    mov  rcFill.rc_top, esi
    mov  eax, CLIENT_W/2 + 2
    mov  rcFill.rc_right, eax
    mov  eax, esi
    add  eax, 12
    mov  rcFill.rc_bottom, eax
    push hBrushLine
    push offset rcFill
    push gMemDC
    call FillRect
    add  esi, 24
    cmp  esi, CLIENT_H - 8
    jl   @@dash

    ; Raquettes
    mov  eax, PADDLE_LX
    mov  rcFill.rc_left, eax
    mov  eax, paddleLY
    mov  rcFill.rc_top, eax
    mov  eax, PADDLE_LX
    add  eax, PADDLE_W
    mov  rcFill.rc_right, eax
    mov  eax, paddleLY
    add  eax, PADDLE_H
    mov  rcFill.rc_bottom, eax
    push hBrushPaddle
    push offset rcFill
    push gMemDC
    call FillRect

    mov  eax, PADDLE_RX
    mov  rcFill.rc_left, eax
    mov  eax, paddleRY
    mov  rcFill.rc_top, eax
    mov  eax, PADDLE_RX
    add  eax, PADDLE_W
    mov  rcFill.rc_right, eax
    mov  eax, paddleRY
    add  eax, PADDLE_H
    mov  rcFill.rc_bottom, eax
    push hBrushPaddle
    push offset rcFill
    push gMemDC
    call FillRect

    ; Balle
    cmp  gameState, ST_MENU
    je   @@noball
    cmp  gameState, ST_DIFF
    je   @@noball
    push hPenNull
    push gMemDC
    call SelectObject
    push hBrushBall
    push gMemDC
    call SelectObject

    mov  eax, ballX
    mov  ebx, ballY
    mov  ecx, ballX
    add  ecx, BALL_D
    mov  edx, ballY
    add  edx, BALL_D
    push edx
    push ecx
    push ebx
    push eax
    push gMemDC
    call Ellipse
@@noball:

    ; Score
    push TRANSPARENT
    push gMemDC
    call SetBkMode

    push hFontHud
    push gMemDC
    call SelectObject
    mov  gOldFont, eax

    push TA_TOP or TA_CENTER
    push gMemDC
    call SetTextAlign

    push COL_TEXT
    push gMemDC
    call SetTextColor

    lea  edi, szScoreBuf
    mov  byte ptr [edi], 0
    mov  eax, scoreL
    lea  edi, szNumBuf
    call IntToStr
    lea  edi, szScoreBuf
    lea  esi, szNumBuf
    call StrCat
    lea  edi, szScoreBuf
    lea  esi, szDash
    call StrCat
    mov  eax, scoreR
    lea  edi, szNumBuf
    call IntToStr
    lea  edi, szScoreBuf
    lea  esi, szNumBuf
    call StrCat

    lea  esi, szScoreBuf
    xor  ecx, ecx
@@slen:
    cmp  byte ptr [esi+ecx], 0
    je   @@sout
    inc  ecx
    jmp  @@slen
@@sout:
    push ecx
    push offset szScoreBuf
    push 12
    push CLIENT_W / 2
    push gMemDC
    call TextOutA

    cmp  soundMuted, 0
    je   @@nomute
    push hFontSmall
    push gMemDC
    call SelectObject
    push COL_MUTED
    push gMemDC
    call SetTextColor
    push TA_LEFT or TA_TOP
    push gMemDC
    call SetTextAlign
    lea  esi, szMute
    xor  ecx, ecx
@@mutel:
    cmp  byte ptr [esi+ecx], 0
    je   @@muteo
    inc  ecx
    jmp  @@mutel
@@muteo:
    push ecx
    push offset szMute
    push 14
    push 12
    push gMemDC
    call TextOutA
    push TA_TOP or TA_CENTER
    push gMemDC
    call SetTextAlign
@@nomute:

    ; Message central
    mov  eax, gameState
    cmp  eax, ST_PLAY
    je   @@blit

    push hFontBig
    push gMemDC
    call SelectObject
    push TA_TOP or TA_CENTER
    push gMemDC
    call SetTextAlign

    mov  eax, gameState
    cmp  eax, ST_MENU
    je   @@menu
    cmp  eax, ST_DIFF
    je   @@diff
    cmp  eax, ST_COUNT
    je   @@mcount
    cmp  eax, ST_PAUSE
    je   @@mp
    cmp  eax, ST_READY
    je   @@mr
    cmp  eax, ST_POINT
    je   @@mpt
    cmp  eax, ST_WIN
    jne  @@mh
    mov  eax, winner
    cmp  eax, WIN_LEFT
    je   @@mw_l
    cmp  gameMode, MODE_AI
    je   @@mw_cpu
    lea  esi, szWinRight
    jmp  @@mdraw
@@mw_cpu:
    lea  esi, szWinCPU
    jmp  @@mdraw
@@mw_l:
    cmp  gameMode, MODE_AI
    je   @@mw_you
    lea  esi, szWinLeft
    jmp  @@mdraw
@@mw_you:
    lea  esi, szWinYou
    jmp  @@mdraw
@@mp:
    push COL_ACCENT
    push gMemDC
    call SetTextColor
    lea  esi, szPaused
    jmp  @@mdraw
@@mr:
    push COL_TEXT
    push gMemDC
    call SetTextColor
    lea  esi, szReady
    jmp  @@mdraw
@@mpt:
    push COL_ACCENT
    push gMemDC
    call SetTextColor
    lea  esi, szPoint
    jmp  @@mdraw
@@menu:
    push COL_TEXT
    push gMemDC
    call SetTextColor
    lea  esi, szMenuTitle
    xor  ecx, ecx
@@mtl:
    cmp  byte ptr [esi+ecx], 0
    je   @@mto
    inc  ecx
    jmp  @@mtl
@@mto:
    push ecx
    push esi
    push CLIENT_H / 2 - 56
    push CLIENT_W / 2
    push gMemDC
    call TextOutA

    push COL_ACCENT
    push gMemDC
    call SetTextColor
    lea  esi, szMenuAI
    xor  ecx, ecx
@@mal:
    cmp  byte ptr [esi+ecx], 0
    je   @@mao
    inc  ecx
    jmp  @@mal
@@mao:
    push ecx
    push esi
    push CLIENT_H / 2 - 16
    push CLIENT_W / 2
    push gMemDC
    call TextOutA

    push COL_ACCENT
    push gMemDC
    call SetTextColor
    lea  esi, szMenu2P
    xor  ecx, ecx
@@m2l:
    cmp  byte ptr [esi+ecx], 0
    je   @@m2o
    inc  ecx
    jmp  @@m2l
@@m2o:
    push ecx
    push esi
    push CLIENT_H / 2 + 16
    push CLIENT_W / 2
    push gMemDC
    call TextOutA
    jmp  @@mh
@@diff:
    push COL_TEXT
    push gMemDC
    call SetTextColor
    lea  esi, szDiffTitle
    xor  ecx, ecx
@@dtl:
    cmp  byte ptr [esi+ecx], 0
    je   @@dto
    inc  ecx
    jmp  @@dtl
@@dto:
    push ecx
    push esi
    push CLIENT_H / 2 - 64
    push CLIENT_W / 2
    push gMemDC
    call TextOutA

    push COL_ACCENT
    push gMemDC
    call SetTextColor
    lea  esi, szDiffEasy
    xor  ecx, ecx
@@del:
    cmp  byte ptr [esi+ecx], 0
    je   @@deo
    inc  ecx
    jmp  @@del
@@deo:
    push ecx
    push esi
    push CLIENT_H / 2 - 24
    push CLIENT_W / 2
    push gMemDC
    call TextOutA

    push COL_ACCENT
    push gMemDC
    call SetTextColor
    lea  esi, szDiffNormal
    xor  ecx, ecx
@@dnl:
    cmp  byte ptr [esi+ecx], 0
    je   @@dno
    inc  ecx
    jmp  @@dnl
@@dno:
    push ecx
    push esi
    push CLIENT_H / 2 + 8
    push CLIENT_W / 2
    push gMemDC
    call TextOutA

    push COL_ACCENT
    push gMemDC
    call SetTextColor
    lea  esi, szDiffHard
    xor  ecx, ecx
@@dhl:
    cmp  byte ptr [esi+ecx], 0
    je   @@dho
    inc  ecx
    jmp  @@dhl
@@dho:
    push ecx
    push esi
    push CLIENT_H / 2 + 40
    push CLIENT_W / 2
    push gMemDC
    call TextOutA
    jmp  @@mh
@@mcount:
    push hFontHuge
    push gMemDC
    call SelectObject
    push COL_ACCENT
    push gMemDC
    call SetTextColor
    push TA_TOP or TA_CENTER
    push gMemDC
    call SetTextAlign
    mov  eax, countLeft
    lea  edi, szNumBuf
    call IntToStr
    lea  esi, szNumBuf
    xor  ecx, ecx
@@cnl:
    cmp  byte ptr [esi+ecx], 0
    je   @@cno
    inc  ecx
    jmp  @@cnl
@@cno:
    push ecx
    push offset szNumBuf
    push CLIENT_H / 2 - 78
    push CLIENT_W / 2
    push gMemDC
    call TextOutA
    jmp  @@mh
@@mdraw:
    xor  ecx, ecx
@@ml:
    cmp  byte ptr [esi+ecx], 0
    je   @@mot
    inc  ecx
    jmp  @@ml
@@mot:
    mov  eax, CLIENT_H / 2 - 24
    cmp  gameState, ST_READY
    je   @@mlow
    cmp  gameState, ST_POINT
    jne  @@mty
@@mlow:
    mov  eax, CLIENT_H / 2 + 48
@@mty:
    push ecx
    push esi
    push eax
    push CLIENT_W / 2
    push gMemDC
    call TextOutA

@@mh:
    push hFontSmall
    push gMemDC
    call SelectObject
    push COL_MUTED
    push gMemDC
    call SetTextColor
    push TA_TOP or TA_CENTER
    push gMemDC
    call SetTextAlign
    mov  eax, gameState
    cmp  eax, ST_MENU
    je   @@help_menu
    cmp  eax, ST_DIFF
    je   @@help_diff
    cmp  gameMode, MODE_AI
    je   @@help_ai
    lea  esi, szHelp2P
    jmp  @@hl
@@help_ai:
    lea  esi, szHelpAI
    jmp  @@hl
@@help_menu:
    lea  esi, szHelpMenu
    jmp  @@hl
@@help_diff:
    lea  esi, szHelpDiff
@@hl:
    xor  ecx, ecx
@@hlen:
    cmp  byte ptr [esi+ecx], 0
    je   @@hot
    inc  ecx
    jmp  @@hlen
@@hot:
    mov  eax, CLIENT_H - 52
    cmp  gameState, ST_MENU
    je   @@hlow
    cmp  gameState, ST_DIFF
    jne  @@hy
@@hlow:
    mov  eax, CLIENT_H / 2 + 78
@@hy:
    push ecx
    push esi
    push eax
    push CLIENT_W / 2
    push gMemDC
    call TextOutA

    push COL_MUTED
    push gMemDC
    call SetTextColor
    lea  esi, szCopy
    xor  ecx, ecx
@@cl:
    cmp  byte ptr [esi+ecx], 0
    je   @@cot
    inc  ecx
    jmp  @@cl
@@cot:
    push ecx
    push esi
    push CLIENT_H - 28
    push CLIENT_W / 2
    push gMemDC
    call TextOutA

@@blit:
    push SRCCOPY
    push 0
    push 0
    push gMemDC
    push CLIENT_H
    push CLIENT_W
    push 0
    push 0
    push hdc
    call BitBlt

    push gOldBmp
    push gMemDC
    call SelectObject
    push gMemBmp
    call DeleteObject
    push gMemDC
    call DeleteDC

    pop  edi
    pop  esi
    pop  ebx
    ret
DrawScene endp

; -----------------------------------------------------------------------------
; WndProc
; -----------------------------------------------------------------------------
WndProc proc hwnd:DWORD, uMsg:DWORD, wParam:DWORD, lParam:DWORD
    push ebx
    push esi
    push edi

    mov  eax, uMsg
    cmp  eax, WM_PAINT
    je   @@paint
    cmp  eax, WM_TIMER
    je   @@timer
    cmp  eax, WM_KEYDOWN
    je   @@key
    cmp  eax, WM_ERASEBKGND
    je   @@erase
    cmp  eax, WM_CLOSE
    je   @@close
    cmp  eax, WM_DESTROY
    je   @@destroy

    push lParam
    push wParam
    push uMsg
    push hwnd
    call DefWindowProcA
    jmp  @@done

@@erase:
    mov  eax, 1
    jmp  @@done

@@paint:
    push offset ps
    push hwnd
    call BeginPaint
    push eax
    call DrawScene
    push offset ps
    push hwnd
    call EndPaint
    xor  eax, eax
    jmp  @@done

@@timer:
    mov  eax, wParam
    cmp  eax, TIMER_ID
    jne  @@td
    call TickGame
    push FALSE
    push NULL
    push hwnd
    call InvalidateRect
@@td:
    xor  eax, eax
    jmp  @@done

@@key:
    mov  eax, wParam
    test lParam, 40000000h
    jnz  @@kd

    cmp  eax, VK_SPACE
    je   @@ksp
    cmp  eax, 'P'
    je   @@kp
    cmp  eax, VK_ESCAPE
    je   @@esc
    cmp  eax, 'M'
    je   @@kmute
    cmp  gameState, ST_MENU
    je   @@kmenu
    cmp  gameState, ST_DIFF
    je   @@kdiff
    jmp  @@kd

@@kmute:
    xor  soundMuted, 1
    cmp  soundMuted, 0
    je   @@kd
    cmp  waveReady, 0
    je   @@kd
    push hWaveOut
    call waveOutReset
    jmp  @@kd

@@kmenu:
    cmp  eax, VK_1
    je   @@kai
    cmp  eax, VK_NUMPAD1
    je   @@kai
    cmp  eax, VK_2
    je   @@k2p
    cmp  eax, VK_NUMPAD2
    je   @@k2p
    jmp  @@kd

@@kdiff:
    cmp  eax, VK_1
    je   @@kde
    cmp  eax, VK_NUMPAD1
    je   @@kde
    cmp  eax, VK_2
    je   @@kdn
    cmp  eax, VK_NUMPAD2
    je   @@kdn
    cmp  eax, VK_3
    je   @@kdh
    cmp  eax, VK_NUMPAD3
    je   @@kdh
    jmp  @@kd

@@kai:
    call ShowDiff
    jmp  @@kd
@@k2p:
    mov  gameMode, MODE_2P
    call StartNewMatch
    jmp  @@kd
@@kde:
    mov  eax, DIFF_EASY
    call SetDifficulty
    call StartNewMatch
    jmp  @@kd
@@kdn:
    mov  eax, DIFF_NORMAL
    call SetDifficulty
    call StartNewMatch
    jmp  @@kd
@@kdh:
    mov  eax, DIFF_HARD
    call SetDifficulty
    call StartNewMatch
    jmp  @@kd

@@esc:
    cmp  gameState, ST_MENU
    je   @@close
    cmp  gameState, ST_DIFF
    je   @@esc_menu
    call ShowMenu
    jmp  @@kd
@@esc_menu:
    call ShowMenu
    jmp  @@kd

@@ksp:
    mov  eax, gameState
    cmp  eax, ST_WIN
    je   @@knew
    cmp  eax, ST_READY
    je   @@ksrv
    cmp  eax, ST_POINT
    je   @@ksrv
    jmp  @@kd
@@knew:
    call ShowMenu
    jmp  @@kd
@@ksrv:
    call StartCountdown
    jmp  @@kd

@@kp:
    cmp  gameState, ST_PLAY
    je   @@pause
    cmp  gameState, ST_PAUSE
    je   @@unpause
    jmp  @@kd
@@pause:
    mov  gameState, ST_PAUSE
    jmp  @@kd
@@unpause:
    mov  gameState, ST_PLAY

@@kd:
    xor  eax, eax
    jmp  @@done

@@close:
    push hwnd
    call DestroyWindow
    xor  eax, eax
    jmp  @@done

@@destroy:
    push TIMER_ID
    push hwnd
    call KillTimer
    call CloseAudio
    push hFontHud
    call DeleteObject
    push hFontBig
    call DeleteObject
    push hFontSmall
    call DeleteObject
    push hFontHuge
    call DeleteObject
    push hBrushBg
    call DeleteObject
    push hBrushHud
    call DeleteObject
    push hBrushLine
    call DeleteObject
    push hBrushPaddle
    call DeleteObject
    push hBrushBall
    call DeleteObject
    push 0
    call PostQuitMessage
    xor  eax, eax

@@done:
    pop  edi
    pop  esi
    pop  ebx
    ret
WndProc endp

; -----------------------------------------------------------------------------
; CreateGameFont : EAX = hauteur -> HFONT
; -----------------------------------------------------------------------------
CreateGameFont proc
    push offset szFontName
    push DEFAULT_PITCH or FF_SWISS
    push DEFAULT_QUALITY
    push CLIP_DEFAULT_PRECIS
    push OUT_DEFAULT_PRECIS
    push DEFAULT_CHARSET
    push 0
    push 0
    push 0
    push FW_BOLD
    push 0
    push 0
    push 0
    push eax
    call CreateFontA
    ret
CreateGameFont endp

; -----------------------------------------------------------------------------
; start
; -----------------------------------------------------------------------------
start:
    push NULL
    call GetModuleHandleA
    mov  hInstance, eax

    call GetTickCount
    mov  rngSeed, eax

    mov  wc.wc_style, CS_HREDRAW or CS_VREDRAW
    mov  wc.wc_lpfnWndProc, offset WndProc
    mov  wc.wc_cbClsExtra, 0
    mov  wc.wc_cbWndExtra, 0
    mov  eax, hInstance
    mov  wc.wc_hInstance, eax

    push 1
    push hInstance
    call LoadIconA
    test eax, eax
    jnz  @@ico
    push IDI_APPLICATION
    push NULL
    call LoadIconA
@@ico:
    mov  wc.wc_hIcon, eax

    push IDC_ARROW
    push NULL
    call LoadCursorA
    mov  wc.wc_hCursor, eax

    mov  wc.wc_hbrBackground, NULL
    mov  wc.wc_lpszMenuName, NULL
    mov  wc.wc_lpszClassName, offset szClassName

    push offset wc
    call RegisterClassA
    test eax, eax
    jz   @@err

    mov  rcWnd.rc_left, 0
    mov  rcWnd.rc_top, 0
    mov  rcWnd.rc_right, CLIENT_W
    mov  rcWnd.rc_bottom, CLIENT_H
    push FALSE
    push WIN_STYLE
    push offset rcWnd
    call AdjustWindowRect

    mov  eax, rcWnd.rc_right
    sub  eax, rcWnd.rc_left
    mov  ebx, rcWnd.rc_bottom
    sub  ebx, rcWnd.rc_top

    push NULL
    push hInstance
    push NULL
    push NULL
    push ebx
    push eax
    push CW_USEDEFAULT
    push CW_USEDEFAULT
    push WIN_STYLE
    push offset szWindowTitle
    push offset szClassName
    push 0
    call CreateWindowExA
    test eax, eax
    jz   @@err
    mov  hWndMain, eax

    push COL_BG
    call CreateSolidBrush
    mov  hBrushBg, eax
    push COL_HUD
    call CreateSolidBrush
    mov  hBrushHud, eax
    push COL_LINE
    call CreateSolidBrush
    mov  hBrushLine, eax
    push COL_PADDLE
    call CreateSolidBrush
    mov  hBrushPaddle, eax
    push COL_BALL
    call CreateSolidBrush
    mov  hBrushBall, eax

    push NULL_PEN
    call GetStockObject
    mov  hPenNull, eax

    mov  eax, 22
    call CreateGameFont
    mov  hFontHud, eax
    mov  eax, 28
    call CreateGameFont
    mov  hFontBig, eax
    mov  eax, 15
    call CreateGameFont
    mov  hFontSmall, eax
    mov  eax, 56
    call CreateGameFont
    mov  hFontHuge, eax

    call InitSounds
    call InitAudio
    mov  eax, DIFF_NORMAL
    call SetDifficulty
    call ShowMenu

    push NULL
    push TIMER_MS
    push TIMER_ID
    push hWndMain
    call SetTimer

    push SW_SHOWNORMAL
    push hWndMain
    call ShowWindow

    push hWndMain
    call UpdateWindow

@@loop:
    push 0
    push 0
    push NULL
    push offset msg
    call GetMessageA
    test eax, eax
    jz   @@ok
    cmp  eax, -1
    je   @@err

    push offset msg
    call TranslateMessage
    push offset msg
    call DispatchMessageA
    jmp  @@loop

@@ok:
    push msg.msg_wParam
    call ExitProcess

@@err:
    push 1
    call ExitProcess

end start