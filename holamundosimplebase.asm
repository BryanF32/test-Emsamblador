.386
.MODEL FLAT, STDCALL
OPTION CASEMAP:NONE

; Librerías mínimas necesarias
includelib C:\masm32\lib\kernel32.lib
includelib C:\masm32\lib\user32.lib

; Constantes básicas
NULL EQU 0
MB_OK EQU 00000000h

; Prototipos de funciones que usaremos
MessageBoxA PROTO :DWORD, :DWORD, :DWORD, :DWORD
ExitProcess PROTO :DWORD

.data
Titulo db "Hola Mundo", 0
Mensaje db "¡Hola desde ensamblador!", 0

.code
start:
    ; Mostrar el cuadro de mensaje
    invoke MessageBoxA, NULL, addr Mensaje, addr Titulo, MB_OK
    
    ; Terminar el programa
    invoke ExitProcess, 0
end start