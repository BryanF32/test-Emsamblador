.386
.model flat, stdcall
option casemap:none
include \masm32\include\windows.inc         ; Constantes y estructuras de Windows
include \masm32\include\kernel32.inc        ; Funciones Kernel32
include \masm32\include\user32.inc          ; Funciones de ventanas
include \masm32\include\gdi32.inc           ; Funciones de gráficos (GDI)
includelib \masm32\lib\kernel32.lib
includelib \masm32\lib\user32.lib
includelib \masm32\lib\gdi32.lib
WinMain PROTO :DWORD,:DWORD,:DWORD,:DWORD    ; Prototipo de WinMain

.data
ClassName db "RelojClass",0                 ; Nombre de la clase de ventana
WindowTitle db "Reloj en ASM",0             ; Título de la ventana
CadenaHora db 128 dup(0)                    ; Buffer para mostrar la hora
Formato db "Fecha: %02u/%02u/%04u  Hora: %02u:%02u:%02u",0   ; Formato de texto
SYSTEMTIME STRUCT
 wYear WORD ?
 wMonth WORD ?
 wDayOfWeek WORD ?
 wDay WORD ?
 wHour WORD ?
 wMinute WORD ?
 wSecond WORD ?
 wMilliseconds WORD ?
SYSTEMTIME ENDS
MyTime SYSTEMTIME <>                        ; Variable que recibe hora del sistema

.data?
hInstance HINSTANCE ?                       ; Handle de instancia
msg MSG <>                                  ; Estructura para mensajes
WndClass WNDCLASS <>                        ; Clase de ventana
hWnd HWND ?                                 ; Handle de ventana

.code

start:
invoke GetModuleHandle,NULL                 ; Obtener instancia del programa
mov hInstance,eax                           ; Guardar en variable global

mov WndClass.style, CS_HREDRAW or CS_VREDRAW ; Redibujar al cambiar tamaño
mov WndClass.lpfnWndProc, offset WndProc     ; Asignar procedimiento de ventana
mov WndClass.cbClsExtra,0
mov WndClass.cbWndExtra,0
mov eax,hInstance
mov WndClass.hInstance,eax
mov WndClass.hbrBackground, COLOR_WINDOW+1   ; Fondo blanco
mov WndClass.lpszClassName, offset ClassName ; Nombre de la clase

invoke RegisterClass, addr WndClass          ; Registrar ventana en el sistema

invoke CreateWindowEx,0,addr ClassName,addr WindowTitle,\
WS_OVERLAPPEDWINDOW,CW_USEDEFAULT,CW_USEDEFAULT,\
400,200,NULL,NULL,hInstance,NULL             ; Crear la ventana
mov hWnd,eax

invoke ShowWindow, hWnd, SW_SHOW             ; Mostrar en pantalla
invoke UpdateWindow, hWnd                    ; Actualizar ventana

MessageLoop:
invoke GetMessage, addr msg,NULL,0,0         ; Tomar mensaje
cmp eax,0
je ExitApp
invoke TranslateMessage,addr msg             ; Traducir (teclado)
invoke DispatchMessage,addr msg              ; Enviar a WndProc
jmp MessageLoop

ExitApp:
invoke ExitProcess,0                         ; Salir del programa

OnPaint PROC hWin:DWORD
LOCAL ps:PAINTSTRUCT
LOCAL hdc:HDC
LOCAL aDay:DWORD
LOCAL aMonth:DWORD
LOCAL aYear:DWORD
LOCAL aHour:DWORD
LOCAL aMin:DWORD
LOCAL aSec:DWORD
invoke BeginPaint,hWin,addr ps               ; Iniciar dibujo
mov hdc,eax
invoke GetLocalTime, addr MyTime             ; Obtener la hora del sistema

movzx eax,WORD PTR MyTime.wDay
mov aDay,eax
movzx eax,WORD PTR MyTime.wMonth
mov aMonth,eax
movzx eax,WORD PTR MyTime.wYear
mov aYear,eax
movzx eax,WORD PTR MyTime.wHour
mov aHour,eax
movzx eax,WORD PTR MyTime.wMinute
mov aMin,eax
movzx eax,WORD PTR MyTime.wSecond
mov aSec,eax

invoke wsprintf,addr CadenaHora,addr Formato,aDay,aMonth,aYear,aHour,aMin,aSec  ; Formatear texto
invoke lstrlen,addr CadenaHora
invoke TextOut,hdc,20,20,addr CadenaHora,eax ; Dibujar texto

invoke MoveToEx,hdc,15,40,NULL               ; Línea decorativa
invoke LineTo,hdc,300,40

invoke EndPaint,hWin,addr ps                 ; Finalizar dibujo
xor eax,eax
ret
OnPaint ENDP

WndProc PROC hWin:DWORD, uMsg:DWORD, wParam:DWORD, lParam:DWORD
.IF uMsg == WM_CREATE
 invoke SetTimer,hWin,1,1000,NULL            ; Refrescar cada segundo
 xor eax,eax
 ret

.ELSEIF uMsg == WM_TIMER
 invoke InvalidateRect,hWin,NULL,TRUE        ; Forzar repintado
 xor eax,eax
 ret

.ELSEIF uMsg == WM_PAINT
 invoke OnPaint,hWin                        ; Llamar rutina de dibujo
 xor eax,eax
 ret

.ELSEIF uMsg == WM_DESTROY
 invoke KillTimer,hWin,1
 invoke PostQuitMessage,0                    ; Enviar mensaje de salida
 xor eax,eax
 ret
.ENDIF

invoke DefWindowProc,hWin,uMsg,wParam,lParam ; Procesar mensajes por defecto
ret
WndProc ENDP
END start
