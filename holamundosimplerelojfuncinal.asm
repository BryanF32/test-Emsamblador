.386
.model flat, stdcall
option casemap:none

include \masm32\include\windows.inc
include \masm32\include\kernel32.inc
include \masm32\include\user32.inc
include \masm32\include\gdi32.inc
include \masm32\include\masm32.inc

includelib \masm32\lib\kernel32.lib
includelib \masm32\lib\user32.lib
includelib \masm32\lib\gdi32.lib
includelib \masm32\lib\masm32.lib

WinMain PROTO :DWORD,:DWORD,:DWORD,:DWORD

.data
ClassName db "RelojClass",0
WindowTitle db "Reloj en ASM",0

CadenaHora db 64 dup(0)
Formato db "%02u:%02u:%02u",0

; Estructura SYSTEMTIME
SYSTEMTIME STRUCT
    wYear       WORD ?
    wMonth      WORD ?
    wDayOfWeek  WORD ?
    wDay        WORD ?
    wHour       WORD ?
    wMinute     WORD ?
    wSecond     WORD ?
    wMilliseconds WORD ?
SYSTEMTIME ENDS

MyTime SYSTEMTIME <>

.data?
hInstance HINSTANCE ?
msg MSG <>
WndClass WNDCLASS <>
hWnd HWND ?

.code

start:
    invoke GetModuleHandle, NULL
    mov hInstance, eax

    ; Registrar la clase de ventana
    mov WndClass.style, CS_HREDRAW or CS_VREDRAW
    mov WndClass.lpfnWndProc, offset WndProc
    mov WndClass.cbClsExtra, 0
    mov WndClass.cbWndExtra, 0
    mov eax, hInstance
    mov WndClass.hInstance, eax
    mov WndClass.hbrBackground, COLOR_WINDOW+1
    mov WndClass.lpszClassName, offset ClassName

    invoke RegisterClass, addr WndClass

    ; Crear la ventana
    invoke CreateWindowEx, 0, addr ClassName, addr WindowTitle,\
           WS_OVERLAPPEDWINDOW, CW_USEDEFAULT, CW_USEDEFAULT,\
           300, 150, NULL, NULL, hInstance, NULL

    mov hWnd, eax

    invoke ShowWindow, hWnd, SW_SHOW
    invoke UpdateWindow, hWnd

    ; Bucle de mensajes
MessageLoop:
    invoke GetMessage, addr msg, NULL, 0, 0
    cmp eax, 0
    je ExitApp
    invoke TranslateMessage, addr msg
    invoke DispatchMessage, addr msg
    jmp MessageLoop

ExitApp:
    invoke ExitProcess, 0

;------------------------------------------------
; PROCESO DE PINTADO
;------------------------------------------------
OnPaint PROC hWin:DWORD

    LOCAL ps:PAINTSTRUCT
    LOCAL hdc:HDC

    invoke BeginPaint, hWin, addr ps
    mov hdc, eax

    ; Obtener la hora actual
    invoke GetLocalTime, addr MyTime

    movzx eax, MyTime.wHour
    movzx ebx, MyTime.wMinute
    movzx ecx, MyTime.wSecond

    invoke wsprintf, addr CadenaHora, addr Formato, eax, ebx, ecx

    ; Obtener longitud de la cadena
    invoke lstrlen, addr CadenaHora

    ; Mostrar texto en ventana
    invoke TextOut, hdc, 50, 40, addr CadenaHora, eax

    invoke EndPaint, hWin, addr ps

    xor eax, eax
    ret

OnPaint ENDP

;------------------------------------------------
; PROCEDIMIENTO DE VENTANA
;------------------------------------------------
WndProc PROC hWin:DWORD, uMsg:DWORD, wParam:DWORD, lParam:DWORD

    .IF uMsg == WM_CREATE
        invoke SetTimer, hWin, 1, 1000, NULL
        xor eax, eax
        ret

    .ELSEIF uMsg == WM_TIMER
        invoke InvalidateRect, hWin, NULL, TRUE
        xor eax, eax
        ret

    .ELSEIF uMsg == WM_PAINT
        invoke OnPaint, hWin
        xor eax, eax
        ret

    .ELSEIF uMsg == WM_DESTROY
        invoke KillTimer, hWin, 1
        invoke PostQuitMessage, 0
        xor eax, eax
        ret
    .ENDIF

    invoke DefWindowProc, hWin, uMsg, wParam, lParam
    ret

WndProc ENDP

END start
