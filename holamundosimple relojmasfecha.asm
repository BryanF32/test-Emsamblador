.386
.model flat, stdcall
option casemap:none

include \masm32\include\windows.inc
include \masm32\include\kernel32.inc
include \masm32\include\user32.inc
include \masm32\include\gdi32.inc

includelib \masm32\lib\kernel32.lib
includelib \masm32\lib\user32.lib
includelib \masm32\lib\gdi32.lib

WinMain PROTO :DWORD,:DWORD,:DWORD,:DWORD

.data
ClassName db "RelojClass",0
WindowTitle db "Reloj en ASM",0

CadenaHora db 128 dup(0)
Formato db "Fecha: %02u/%02u/%04u  Hora: %02u:%02u:%02u",0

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
           400, 200, NULL, NULL, hInstance, NULL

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
; PROCESO DE PINTADO (ahora muestra fecha + hora)
;------------------------------------------------
OnPaint PROC hWin:DWORD

    LOCAL ps:PAINTSTRUCT
    LOCAL hdc:HDC

    ; registros temporales para pasar a wsprintf
    LOCAL aDay:DWORD
    LOCAL aMonth:DWORD
    LOCAL aYear:DWORD
    LOCAL aHour:DWORD
    LOCAL aMin:DWORD
    LOCAL aSec:DWORD

    invoke BeginPaint, hWin, addr ps
    mov hdc, eax

    ; Obtener la hora y fecha actual
    invoke GetLocalTime, addr MyTime

    ; Extraer campos (usar WORD PTR)
    movzx eax, WORD PTR MyTime.wDay
    mov aDay, eax

    movzx eax, WORD PTR MyTime.wMonth
    mov aMonth, eax

    movzx eax, WORD PTR MyTime.wYear
    mov aYear, eax

    movzx eax, WORD PTR MyTime.wHour
    mov aHour, eax

    movzx eax, WORD PTR MyTime.wMinute
    mov aMin, eax

    movzx eax, WORD PTR MyTime.wSecond
    mov aSec, eax

    ; Formatear: Fecha: DD/MM/YYYY  Hora: HH:MM:SS
    ; pasar DWORDs en el orden correcto (day,month,year,hour,min,sec)
    invoke wsprintf, addr CadenaHora, addr Formato, aDay, aMonth, aYear, aHour, aMin, aSec

    ; Obtener longitud y dibujar la cadena
    invoke lstrlen, addr CadenaHora        ; eax = longitud
    invoke TextOut, hdc, 20, 20, addr CadenaHora, eax

    ; (Opcional) dibujar la hora grande debajo (solo hora)
    ; Formato simple solo hora (reuse CadenaHora)
    ; FormatoHora db "%02u:%02u:%02u",0
    ; invoke wsprintf, addr CadenaHora, addr FormatoHora, aHour, aMin, aSec
    ; invoke lstrlen, addr CadenaHora
    ; invoke TextOut, hdc, 20, 50, addr CadenaHora, eax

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
        ; invalidar para que se repinte cada segundo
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
