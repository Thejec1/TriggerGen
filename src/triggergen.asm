; TriggerGen - native Windows x86-64 text expander
; NASM syntax, Win32 API only.

bits 64
default rel

global WinMainCRTStartup

extern GetModuleHandleW
extern CreateMutexW
extern GetLastError
extern CloseHandle
extern CreateFileW
extern ReadFile
extern WriteFile
extern FlushFileBuffers
extern MoveFileExW
extern CreateDirectoryW
extern GetEnvironmentVariableW
extern LoadLibraryW
extern FreeLibrary
extern GlobalAlloc
extern GlobalLock
extern GlobalUnlock
extern GlobalFree
extern ExitProcess

extern RegisterClassExW
extern CreateWindowExW
extern DefWindowProcW
extern ShowWindow
extern SetForegroundWindow
extern GetMessageW
extern TranslateMessage
extern DispatchMessageW
extern PostQuitMessage
extern LoadIconW
extern LoadCursorW
extern SetWindowsHookExW
extern CallNextHookEx
extern UnhookWindowsHookEx
extern ToUnicodeEx
extern GetKeyboardLayout
extern GetKeyState
extern GetForegroundWindow
extern GetFocus
extern GetWindowThreadProcessId
extern RegisterClipboardFormatW
extern OpenClipboard
extern EmptyClipboard
extern SetClipboardData
extern CloseClipboard
extern SendInput
extern SendMessageW
extern GetWindowTextW
extern SetWindowTextW
extern MessageBoxW
extern CreatePopupMenu
extern AppendMenuW
extern TrackPopupMenu
extern DestroyMenu
extern GetCursorPos
extern RegisterWindowMessageW
extern FindWindowW

extern Shell_NotifyIconW

%define MAX_TRIGGERS        32
%define MAX_TRIGGER_CHARS   64
%define MAX_REPL_CHARS      1024
%define TYPED_CAPACITY      128
%define TRIGGER_BYTES       ((MAX_TRIGGER_CHARS + 1) * 2)
%define REPL_BYTES          ((MAX_REPL_CHARS + 1) * 2)
%define STYLE_BYTES         (MAX_REPL_CHARS + 1)
%define INPUT_SIZE          40
%define MAX_INPUTS          ((MAX_TRIGGER_CHARS + MAX_REPL_CHARS) * 2)
%define RTF_CAPACITY        32768

%define WM_CREATE           0x0001
%define WM_DESTROY          0x0002
%define WM_CLOSE            0x0010
%define WM_COMMAND          0x0111
%define WM_LBUTTONDBLCLK    0x0203
%define WM_RBUTTONUP        0x0205
%define WM_CONTEXTMENU      0x007B
%define WM_TRAY             0x8001

%define WH_KEYBOARD_LL      13
%define WH_MOUSE_LL         14
%define WM_KEYDOWN          0x0100
%define WM_KEYUP            0x0101
%define WM_SYSKEYDOWN       0x0104
%define WM_SYSKEYUP         0x0105
%define WM_LBUTTONDOWN      0x0201
%define WM_RBUTTONDOWN      0x0204
%define WM_MBUTTONDOWN      0x0207
%define WM_XBUTTONDOWN      0x020B
%define LLKHF_INJECTED      0x10

%define VK_BACK             0x08
%define VK_TAB              0x09
%define VK_RETURN           0x0D
%define VK_SHIFT            0x10
%define VK_CONTROL          0x11
%define VK_MENU             0x12
%define VK_CAPITAL          0x14
%define VK_ESCAPE           0x1B
%define VK_PRIOR            0x21
%define VK_NEXT             0x22
%define VK_END              0x23
%define VK_HOME             0x24
%define VK_LEFT             0x25
%define VK_UP               0x26
%define VK_RIGHT            0x27
%define VK_DOWN             0x28
%define VK_DELETE           0x2E
%define VK_LWIN             0x5B
%define VK_RWIN             0x5C
%define VK_NUMLOCK          0x90
%define VK_SCROLL           0x91
%define VK_B                0x42
%define VK_I                0x49
%define VK_U                0x55
%define VK_LSHIFT           0xA0
%define VK_RSHIFT           0xA1
%define VK_LCONTROL         0xA2
%define VK_RCONTROL         0xA3
%define VK_LMENU            0xA4
%define VK_RMENU            0xA5

%define WS_CHILD            0x40000000
%define WS_VISIBLE          0x10000000
%define WS_TABSTOP          0x00010000
%define WS_BORDER           0x00800000
%define WS_VSCROLL          0x00200000
%define WS_CAPTION          0x00C00000
%define WS_SYSMENU          0x00080000
%define WS_MINIMIZEBOX      0x00020000
%define LBS_NOTIFY          0x0001
%define ES_MULTILINE        0x0004
%define ES_AUTOHSCROLL      0x0080
%define ES_AUTOVSCROLL      0x0040
%define ES_WANTRETURN       0x1000

%define SW_HIDE             0
%define SW_SHOW             5
%define CW_USEDEFAULT       0x80000000

%define LB_ADDSTRING        0x0180
%define LB_RESETCONTENT     0x0184
%define LB_SETCURSEL        0x0186
%define LB_GETCURSEL        0x0188
%define LBN_SELCHANGE       1
%define EM_SETLIMITTEXT     0x00C5
%define EM_SETSEL           0x00B1
%define EM_GETCHARFORMAT    0x043A
%define EM_SETCHARFORMAT    0x0444
%define SCF_SELECTION       0x0001
%define SCF_ALL             0x0004
%define CFM_BOLD            0x00000001
%define CFM_ITALIC          0x00000002
%define CFM_UNDERLINE       0x00000004
%define CFM_STYLES          (CFM_BOLD | CFM_ITALIC | CFM_UNDERLINE)

%define ID_LIST             1000
%define ID_TRIGGER          1001
%define ID_REPLACEMENT      1002
%define ID_NEW              1003
%define ID_SAVE             1004
%define ID_DELETE           1005
%define ID_TRAY_EDIT        2001
%define ID_TRAY_EXIT        2002

%define NIM_ADD             0
%define NIM_DELETE          2
%define NIF_MESSAGE         1
%define NIF_ICON            2
%define NIF_TIP             4

%define TPM_RIGHTBUTTON     0x0002
%define TPM_RETURNCMD       0x0100
%define MF_STRING           0

%define GENERIC_READ        0x80000000
%define GENERIC_WRITE       0x40000000
%define FILE_SHARE_READ     1
%define OPEN_EXISTING       3
%define CREATE_ALWAYS       2
%define FILE_ATTRIBUTE_NORMAL 0x80
%define INVALID_HANDLE_VALUE -1
%define MOVEFILE_REPLACE_EXISTING 1
%define MOVEFILE_WRITE_THROUGH 8

%define INPUT_KEYBOARD      1
%define KEYEVENTF_KEYUP     2
%define KEYEVENTF_UNICODE   4
%define CF_UNICODETEXT      13
%define GMEM_MOVEABLE       2

%define MB_OK               0
%define MB_ICONERROR        0x10
%define MB_ICONWARNING      0x30

section .data
align 8
class_name:             dw 'T','r','i','g','g','e','r','G','e','n','W','i','n','d','o','w',0
window_title:           dw 'T','r','i','g','g','e','r','G','e','n',' ','-',' ','E','d','i','t',' ','T','r','i','g','g','e','r','s',0
mutex_name:             dw 'L','o','c','a','l','\','T','r','i','g','g','e','r','G','e','n','S','i','n','g','l','e','I','n','s','t','a','n','c','e',0
taskbar_msg_name:       dw 'T','a','s','k','b','a','r','C','r','e','a','t','e','d',0
tray_tip:               dw 'T','r','i','g','g','e','r','G','e','n',0
tray_edit_text:         dw 'E','d','i','t',' ','t','r','i','g','g','e','r','s',0
tray_exit_text:         dw 'E','x','i','t',0

static_class:           dw 'S','T','A','T','I','C',0
edit_class:             dw 'E','D','I','T',0
rich_edit_class:        dw 'R','I','C','H','E','D','I','T','5','0','W',0
listbox_class:          dw 'L','I','S','T','B','O','X',0
button_class:           dw 'B','U','T','T','O','N',0
msftedit_dll:           dw 'M','s','f','t','e','d','i','t','.','d','l','l',0
rtf_format_name:        dw 'R','i','c','h',' ','T','e','x','t',' ','F','o','r','m','a','t',0
trigger_label:          dw 'T','r','i','g','g','e','r',':',0
replacement_label:      dw 'R','e','p','l','a','c','e','m','e','n','t',':',0
new_text:               dw 'N','e','w',0
save_text:              dw 'S','a','v','e',0
delete_text:            dw 'D','e','l','e','t','e',0
empty_text:             dw 0

appdata_name:           dw 'A','P','P','D','A','T','A',0
dot_path:               dw '.',0
app_dir_suffix:         dw '\','T','r','i','g','g','e','r','G','e','n',0
config_suffix:          dw '\','t','r','i','g','g','e','r','s','.','d','a','t',0
temp_suffix:            dw '\','t','r','i','g','g','e','r','s','.','t','m','p',0

error_title:            dw 'T','r','i','g','g','e','r','G','e','n',' ','e','r','r','o','r',0
hook_error:             dw 'T','h','e',' ','g','l','o','b','a','l',' ','k','e','y','b','o','a','r','d',' ','h','o','o','k',' ','c','o','u','l','d',' ','n','o','t',' ','b','e',' ','i','n','s','t','a','l','l','e','d','.',0
trigger_required:       dw 'E','n','t','e','r',' ','a',' ','t','r','i','g','g','e','r',' ','b','e','f','o','r','e',' ','s','a','v','i','n','g','.',0
duplicate_trigger:      dw 'T','h','a','t',' ','t','r','i','g','g','e','r',' ','a','l','r','e','a','d','y',' ','e','x','i','s','t','s','.',0
too_many_triggers:      dw 'T','h','e',' ','l','i','m','i','t',' ','o','f',' ','3','2',' ','t','r','i','g','g','e','r','s',' ','h','a','s',' ','b','e','e','n',' ','r','e','a','c','h','e','d','.',0
save_error:             dw 'T','h','e',' ','t','r','i','g','g','e','r',' ','f','i','l','e',' ','c','o','u','l','d',' ','n','o','t',' ','b','e',' ','s','a','v','e','d','.',0
replacement_too_long:  dw 'T','h','e',' ','r','e','p','l','a','c','e','m','e','n','t',' ','i','s',' ','t','o','o',' ','l','o','n','g',' ','a','f','t','e','r',' ','l','i','n','e',' ','b','r','e','a','k','s',' ','a','r','e',' ','s','a','v','e','d','.',0

rtf_prefix:             db '{\rtf1\ansi\deff0 ',0
rtf_suffix:             db '}',0
rtf_b_on:               db '\b ',0
rtf_b_off:              db '\b0 ',0
rtf_i_on:               db '\i ',0
rtf_i_off:              db '\i0 ',0
rtf_u_on:               db '\ul ',0
rtf_u_off:              db '\ul0 ',0
rtf_par:                db '\par ',0
rtf_tab:                db '\tab ',0

align 16
config_blob:
config_magic:           dd 0x31475254              ; "TGR1"
config_version:         dd 2
config_count:           dd 0
config_reserved:        dd 0
trigger_lengths:        times MAX_TRIGGERS dd 0
replacement_lengths:    times MAX_TRIGGERS dd 0
trigger_texts:          times MAX_TRIGGERS * (MAX_TRIGGER_CHARS + 1) dw 0
replacement_texts:      times MAX_TRIGGERS * (MAX_REPL_CHARS + 1) dw 0
style_bytes:            times MAX_TRIGGERS * STYLE_BYTES db 0
config_end:

%define OLD_CONFIG_SIZE (style_bytes - config_blob)
%define CONFIG_SIZE (config_end - config_blob)

section .bss
align 16
hinstance:              resq 1
hmutex:                 resq 1
hrichedit:              resq 1
hwnd_main:              resq 1
hwnd_list:              resq 1
hwnd_trigger:           resq 1
hwnd_replacement:       resq 1
hook_handle:            resq 1
mouse_hook_handle:      resq 1
last_foreground:        resq 1
taskbar_message:        resd 1
current_selection:      resd 1
is_injecting:           resd 1
typed_length:           resd 1
bytes_transferred:      resd 1
rtf_clipboard_format:   resd 1
rtf_length:             resd 1

wc:                     resb 80
msg:                    resb 48
notify_data:            resb 976
cursor_point:           resb 8
config_dir:             resw 1024
config_path:            resw 1024
temp_path:              resw 1024
typed_buffer:           resw TYPED_CAPACITY
trigger_temp:           resw MAX_TRIGGER_CHARS + 1
replacement_temp:       resw (MAX_REPL_CHARS * 2) + 1
style_temp:             resb STYLE_BYTES
char_format:            resb 92
rtf_buffer:             resb RTF_CAPACITY
input_buffer:           resb MAX_INPUTS * INPUT_SIZE
key_state:              resb 256
config_backup:          resb CONFIG_SIZE

section .text

; ---------------------------------------------------------------------------
; Process entry and message loop
; ---------------------------------------------------------------------------
WinMainCRTStartup:
    push rbp
    mov rbp, rsp
    sub rsp, 128

    xor ecx, ecx
    call GetModuleHandleW
    mov [hinstance], rax

    xor ecx, ecx
    xor edx, edx
    lea r8, [mutex_name]
    call CreateMutexW
    mov [hmutex], rax
    test rax, rax
    jz .fatal_exit
    call GetLastError
    cmp eax, 183
    jne .not_running

    lea rcx, [class_name]
    xor edx, edx
    call FindWindowW
    test rax, rax
    jz .already_done
    mov [rbp - 8], rax
    mov rcx, rax
    mov edx, SW_SHOW
    call ShowWindow
    mov rcx, [rbp - 8]
    call SetForegroundWindow
.already_done:
    mov rcx, [hmutex]
    call CloseHandle
    xor ecx, ecx
    call ExitProcess

.not_running:
    lea rcx, [msftedit_dll]
    call LoadLibraryW
    mov [hrichedit], rax
    test rax, rax
    jz .fatal_exit
    lea rcx, [rtf_format_name]
    call RegisterClipboardFormatW
    mov [rtf_clipboard_format], eax
    test eax, eax
    jz .fatal_exit
    call init_paths
    call load_config
    call initialize_key_state
    mov dword [current_selection], -1

    lea rcx, [taskbar_msg_name]
    call RegisterWindowMessageW
    mov [taskbar_message], eax

    lea rdi, [wc]
    xor eax, eax
    mov ecx, 10
    rep stosq
    mov dword [wc], 80
    mov dword [wc + 4], 3
    lea rax, [window_proc]
    mov [wc + 8], rax
    mov rax, [hinstance]
    mov [wc + 24], rax
    xor ecx, ecx
    mov edx, 32512
    call LoadIconW
    mov [wc + 32], rax
    mov [wc + 72], rax
    xor ecx, ecx
    mov edx, 32512
    call LoadCursorW
    mov [wc + 40], rax
    mov qword [wc + 48], 6
    lea rax, [class_name]
    mov [wc + 64], rax
    lea rcx, [wc]
    call RegisterClassExW
    test ax, ax
    jz .fatal_exit

    xor ecx, ecx
    lea rdx, [class_name]
    lea r8, [window_title]
    mov r9d, WS_CAPTION | WS_SYSMENU | WS_MINIMIZEBOX
    mov dword [rsp + 32], CW_USEDEFAULT
    mov dword [rsp + 40], CW_USEDEFAULT
    mov qword [rsp + 48], 650
    mov qword [rsp + 56], 410
    mov qword [rsp + 64], 0
    mov qword [rsp + 72], 0
    mov rax, [hinstance]
    mov [rsp + 80], rax
    mov qword [rsp + 88], 0
    call CreateWindowExW
    test rax, rax
    jz .fatal_exit
    mov [hwnd_main], rax

    call tray_add

    mov ecx, WH_KEYBOARD_LL
    lea rdx, [keyboard_proc]
    mov r8, [hinstance]
    xor r9d, r9d
    call SetWindowsHookExW
    mov [hook_handle], rax
    test rax, rax
    jz .hook_failed

    mov ecx, WH_MOUSE_LL
    lea rdx, [mouse_proc]
    mov r8, [hinstance]
    xor r9d, r9d
    call SetWindowsHookExW
    mov [mouse_hook_handle], rax
    test rax, rax
    jnz .message_loop

.hook_failed:
    xor ecx, ecx
    lea rdx, [hook_error]
    lea r8, [error_title]
    mov r9d, MB_OK | MB_ICONERROR
    call MessageBoxW
    jmp .cleanup

.message_loop:
    lea rcx, [msg]
    xor edx, edx
    xor r8d, r8d
    xor r9d, r9d
    call GetMessageW
    cmp eax, 0
    jle .cleanup
    lea rcx, [msg]
    call TranslateMessage
    lea rcx, [msg]
    call DispatchMessageW
    jmp .message_loop

.cleanup:
    mov rcx, [mouse_hook_handle]
    test rcx, rcx
    jz .no_mouse_unhook
    call UnhookWindowsHookEx
.no_mouse_unhook:
    mov rcx, [hook_handle]
    test rcx, rcx
    jz .no_unhook
    call UnhookWindowsHookEx
.no_unhook:
    call tray_delete
.fatal_exit:
    mov rcx, [hrichedit]
    test rcx, rcx
    jz .no_free_richedit
    call FreeLibrary
.no_free_richedit:
    mov rcx, [hmutex]
    test rcx, rcx
    jz .exit
    call CloseHandle
.exit:
    xor ecx, ecx
    call ExitProcess

; ---------------------------------------------------------------------------
; Main editor window
; ---------------------------------------------------------------------------
window_proc:
    push rbp
    mov rbp, rsp
    sub rsp, 96
    mov [rbp - 8], rcx
    mov [rbp - 16], rdx
    mov [rbp - 24], r8
    mov [rbp - 32], r9

    mov eax, [taskbar_message]
    test eax, eax
    jz .known_messages
    cmp edx, eax
    jne .known_messages
    call tray_add
    xor eax, eax
    jmp .return

.known_messages:
    cmp edx, WM_CREATE
    je .create
    cmp edx, WM_COMMAND
    je .command
    cmp edx, WM_TRAY
    je .tray
    cmp edx, WM_CLOSE
    je .close
    cmp edx, WM_DESTROY
    je .destroy
    jmp .default

.create:
    mov rcx, [rbp - 8]
    call create_editor_controls
    xor eax, eax
    jmp .return

.command:
    mov rax, [rbp - 24]
    movzx edx, ax
    shr rax, 16
    movzx ecx, ax
    cmp edx, ID_LIST
    jne .check_new
    cmp ecx, LBN_SELCHANGE
    jne .handled
    call load_selected
    jmp .handled
.check_new:
    cmp edx, ID_NEW
    jne .check_save
    call new_entry
    jmp .handled
.check_save:
    cmp edx, ID_SAVE
    jne .check_delete
    call save_entry
    jmp .handled
.check_delete:
    cmp edx, ID_DELETE
    jne .handled
    call delete_entry
.handled:
    xor eax, eax
    jmp .return

.tray:
    mov eax, [rbp - 32]
    cmp eax, WM_RBUTTONUP
    je .tray_menu
    cmp eax, WM_CONTEXTMENU
    je .tray_menu
    cmp eax, WM_LBUTTONDBLCLK
    jne .handled
    call show_editor
    jmp .handled
.tray_menu:
    call show_tray_menu
    jmp .handled

.close:
    mov rcx, [rbp - 8]
    mov edx, SW_HIDE
    call ShowWindow
    xor eax, eax
    jmp .return

.destroy:
    xor ecx, ecx
    call PostQuitMessage
    xor eax, eax
    jmp .return

.default:
    mov rcx, [rbp - 8]
    mov rdx, [rbp - 16]
    mov r8, [rbp - 24]
    mov r9, [rbp - 32]
    call DefWindowProcW
.return:
    leave
    ret

create_editor_controls:
    push rbp
    mov rbp, rsp
    sub rsp, 128
    mov [rbp - 8], rcx

    xor ecx, ecx
    lea rdx, [listbox_class]
    xor r8d, r8d
    mov r9d, WS_CHILD | WS_VISIBLE | WS_TABSTOP | WS_BORDER | WS_VSCROLL | LBS_NOTIFY
    mov qword [rsp + 32], 12
    mov qword [rsp + 40], 12
    mov qword [rsp + 48], 180
    mov qword [rsp + 56], 345
    mov rax, [rbp - 8]
    mov [rsp + 64], rax
    mov qword [rsp + 72], ID_LIST
    mov rax, [hinstance]
    mov [rsp + 80], rax
    mov qword [rsp + 88], 0
    call CreateWindowExW
    mov [hwnd_list], rax

    xor ecx, ecx
    lea rdx, [static_class]
    lea r8, [trigger_label]
    mov r9d, WS_CHILD | WS_VISIBLE
    mov qword [rsp + 32], 207
    mov qword [rsp + 40], 14
    mov qword [rsp + 48], 390
    mov qword [rsp + 56], 20
    mov rax, [rbp - 8]
    mov [rsp + 64], rax
    mov qword [rsp + 72], 0
    mov rax, [hinstance]
    mov [rsp + 80], rax
    mov qword [rsp + 88], 0
    call CreateWindowExW

    xor ecx, ecx
    lea rdx, [edit_class]
    xor r8d, r8d
    mov r9d, WS_CHILD | WS_VISIBLE | WS_TABSTOP | WS_BORDER | ES_AUTOHSCROLL
    mov qword [rsp + 32], 207
    mov qword [rsp + 40], 36
    mov qword [rsp + 48], 410
    mov qword [rsp + 56], 25
    mov rax, [rbp - 8]
    mov [rsp + 64], rax
    mov qword [rsp + 72], ID_TRIGGER
    mov rax, [hinstance]
    mov [rsp + 80], rax
    mov qword [rsp + 88], 0
    call CreateWindowExW
    mov [hwnd_trigger], rax
    mov rcx, rax
    mov edx, EM_SETLIMITTEXT
    mov r8d, MAX_TRIGGER_CHARS
    xor r9d, r9d
    call SendMessageW

    xor ecx, ecx
    lea rdx, [static_class]
    lea r8, [replacement_label]
    mov r9d, WS_CHILD | WS_VISIBLE
    mov qword [rsp + 32], 207
    mov qword [rsp + 40], 72
    mov qword [rsp + 48], 390
    mov qword [rsp + 56], 20
    mov rax, [rbp - 8]
    mov [rsp + 64], rax
    mov qword [rsp + 72], 0
    mov rax, [hinstance]
    mov [rsp + 80], rax
    mov qword [rsp + 88], 0
    call CreateWindowExW

    xor ecx, ecx
    lea rdx, [rich_edit_class]
    xor r8d, r8d
    mov r9d, WS_CHILD | WS_VISIBLE | WS_TABSTOP | WS_BORDER | WS_VSCROLL | ES_MULTILINE | ES_AUTOVSCROLL | ES_WANTRETURN
    mov qword [rsp + 32], 207
    mov qword [rsp + 40], 94
    mov qword [rsp + 48], 410
    mov qword [rsp + 56], 220
    mov rax, [rbp - 8]
    mov [rsp + 64], rax
    mov qword [rsp + 72], ID_REPLACEMENT
    mov rax, [hinstance]
    mov [rsp + 80], rax
    mov qword [rsp + 88], 0
    call CreateWindowExW
    mov [hwnd_replacement], rax
    mov rcx, rax
    mov edx, EM_SETLIMITTEXT
    mov r8d, MAX_REPL_CHARS
    xor r9d, r9d
    call SendMessageW

    xor ecx, ecx
    lea rdx, [button_class]
    lea r8, [new_text]
    mov r9d, WS_CHILD | WS_VISIBLE | WS_TABSTOP
    mov qword [rsp + 32], 207
    mov qword [rsp + 40], 327
    mov qword [rsp + 48], 90
    mov qword [rsp + 56], 30
    mov rax, [rbp - 8]
    mov [rsp + 64], rax
    mov qword [rsp + 72], ID_NEW
    mov rax, [hinstance]
    mov [rsp + 80], rax
    mov qword [rsp + 88], 0
    call CreateWindowExW

    xor ecx, ecx
    lea rdx, [button_class]
    lea r8, [save_text]
    mov r9d, WS_CHILD | WS_VISIBLE | WS_TABSTOP
    mov qword [rsp + 32], 307
    mov qword [rsp + 40], 327
    mov qword [rsp + 48], 90
    mov qword [rsp + 56], 30
    mov rax, [rbp - 8]
    mov [rsp + 64], rax
    mov qword [rsp + 72], ID_SAVE
    mov rax, [hinstance]
    mov [rsp + 80], rax
    mov qword [rsp + 88], 0
    call CreateWindowExW

    xor ecx, ecx
    lea rdx, [button_class]
    lea r8, [delete_text]
    mov r9d, WS_CHILD | WS_VISIBLE | WS_TABSTOP
    mov qword [rsp + 32], 407
    mov qword [rsp + 40], 327
    mov qword [rsp + 48], 90
    mov qword [rsp + 56], 30
    mov rax, [rbp - 8]
    mov [rsp + 64], rax
    mov qword [rsp + 72], ID_DELETE
    mov rax, [hinstance]
    mov [rsp + 80], rax
    mov qword [rsp + 88], 0
    call CreateWindowExW

    call refresh_list
    leave
    ret

show_editor:
    push rbp
    mov rbp, rsp
    sub rsp, 32
    mov rcx, [hwnd_main]
    mov edx, SW_SHOW
    call ShowWindow
    mov rcx, [hwnd_main]
    call SetForegroundWindow
    leave
    ret

refresh_list:
    push rbp
    mov rbp, rsp
    push r12
    sub rsp, 40
    mov rcx, [hwnd_list]
    mov edx, LB_RESETCONTENT
    xor r8d, r8d
    xor r9d, r9d
    call SendMessageW
    xor r12d, r12d
.loop:
    cmp r12d, [config_count]
    jae .done
    mov eax, r12d
    imul rax, TRIGGER_BYTES
    lea r9, [trigger_texts]
    add r9, rax
    mov rcx, [hwnd_list]
    mov edx, LB_ADDSTRING
    xor r8d, r8d
    call SendMessageW
    inc r12d
    jmp .loop
.done:
    mov dword [current_selection], -1
    mov rcx, [hwnd_trigger]
    lea rdx, [empty_text]
    call SetWindowTextW
    mov rcx, [hwnd_replacement]
    lea rdx, [empty_text]
    call SetWindowTextW
    call reset_replacement_format
    add rsp, 40
    pop r12
    pop rbp
    ret

new_entry:
    push rbp
    mov rbp, rsp
    sub rsp, 32
    mov dword [current_selection], -1
    mov rcx, [hwnd_list]
    mov edx, LB_SETCURSEL
    mov r8, -1
    xor r9d, r9d
    call SendMessageW
    mov rcx, [hwnd_trigger]
    lea rdx, [empty_text]
    call SetWindowTextW
    mov rcx, [hwnd_replacement]
    lea rdx, [empty_text]
    call SetWindowTextW
    call reset_replacement_format
    leave
    ret

load_selected:
    push rbp
    mov rbp, rsp
    push r12
    sub rsp, 40
    mov rcx, [hwnd_list]
    mov edx, LB_GETCURSEL
    xor r8d, r8d
    xor r9d, r9d
    call SendMessageW
    cmp eax, -1
    je .done
    cmp eax, [config_count]
    jae .done
    mov r12d, eax
    mov [current_selection], eax

    imul rax, r12, TRIGGER_BYTES
    lea rdx, [trigger_texts]
    add rdx, rax
    mov rcx, [hwnd_trigger]
    call SetWindowTextW

    imul rax, r12, REPL_BYTES
    lea rdx, [replacement_texts]
    add rdx, rax
    mov rcx, [hwnd_replacement]
    call SetWindowTextW
    mov ecx, r12d
    call apply_replacement_styles
.done:
    add rsp, 40
    pop r12
    pop rbp
    ret

; ecx = replacement length, writes one style bitmask per UTF-16 code unit.
capture_replacement_styles:
    push rbp
    mov rbp, rsp
    push r12
    push r13
    push r14
    push rdi
    sub rsp, 32
    mov r12d, ecx
    xor r13d, r13d
    xor r14d, r14d
.loop:
    cmp r13d, r12d
    jae .done
    test r13d, r13d
    jz .capture
    lea rax, [replacement_temp]
    cmp word [rax + r13 * 2], 10
    jne .capture
    cmp word [rax + r13 * 2 - 2], 13
    jne .capture
    lea rdx, [style_temp]
    mov al, [rdx + r13 - 1]
    mov [rdx + r13], al
    inc r13d
    jmp .loop
.capture:
    mov rcx, [hwnd_replacement]
    mov edx, EM_SETSEL
    mov r8d, r14d
    mov r9d, r14d
    inc r9d
    call SendMessageW
    lea rdi, [char_format]
    xor eax, eax
    mov ecx, 23
    rep stosd
    mov dword [char_format], 92
    mov rcx, [hwnd_replacement]
    mov edx, EM_GETCHARFORMAT
    mov r8d, SCF_SELECTION
    lea r9, [char_format]
    call SendMessageW
    mov eax, [char_format + 8]
    and eax, CFM_STYLES
    lea rdx, [style_temp]
    mov [rdx + r13], al
    inc r13d
    inc r14d
    jmp .loop
.done:
    mov rcx, [hwnd_replacement]
    mov edx, EM_SETSEL
    xor r8d, r8d
    xor r9d, r9d
    call SendMessageW
    add rsp, 32
    pop rdi
    pop r14
    pop r13
    pop r12
    pop rbp
    ret

; ecx = trigger index
apply_replacement_styles:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    push rdi
    sub rsp, 32
    mov r12d, ecx
    lea rax, [replacement_lengths]
    mov r13d, [rax + r12 * 4]
    imul rax, r12, STYLE_BYTES
    lea r14, [style_bytes]
    add r14, rax
    imul rax, r12, REPL_BYTES
    lea rbx, [replacement_texts]
    add rbx, rax
    xor r12d, r12d
    xor r15d, r15d
.loop:
    cmp r12d, r13d
    jae .done
    test r12d, r12d
    jz .apply
    cmp word [rbx + r12 * 2], 10
    jne .apply
    cmp word [rbx + r12 * 2 - 2], 13
    jne .apply
    inc r12d
    jmp .loop
.apply:
    mov rcx, [hwnd_replacement]
    mov edx, EM_SETSEL
    mov r8d, r15d
    mov r9d, r15d
    inc r9d
    call SendMessageW
    lea rdi, [char_format]
    xor eax, eax
    mov ecx, 23
    rep stosd
    mov dword [char_format], 92
    mov dword [char_format + 4], CFM_STYLES
    movzx eax, byte [r14 + r12]
    mov [char_format + 8], eax
    mov rcx, [hwnd_replacement]
    mov edx, EM_SETCHARFORMAT
    mov r8d, SCF_SELECTION
    lea r9, [char_format]
    call SendMessageW
    inc r12d
    inc r15d
    jmp .loop
.done:
    mov rcx, [hwnd_replacement]
    mov edx, EM_SETSEL
    xor r8d, r8d
    xor r9d, r9d
    call SendMessageW
    add rsp, 32
    pop rdi
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

reset_replacement_format:
    push rbp
    mov rbp, rsp
    push rdi
    sub rsp, 40
    lea rdi, [char_format]
    xor eax, eax
    mov ecx, 23
    rep stosd
    mov dword [char_format], 92
    mov dword [char_format + 4], CFM_STYLES
    mov rcx, [hwnd_replacement]
    mov edx, EM_SETCHARFORMAT
    mov r8d, SCF_ALL
    lea r9, [char_format]
    call SendMessageW
    add rsp, 40
    pop rdi
    pop rbp
    ret

; ecx = virtual key, returns eax = 1 when a rich-text shortcut was handled.
handle_editor_shortcut:
    push rbp
    mov rbp, rsp
    push r12
    sub rsp, 40
    mov r12d, ecx
    test byte [key_state + VK_CONTROL], 0x80
    jz .not_handled
    test byte [key_state + VK_MENU], 0x80
    jnz .not_handled
    call GetFocus
    cmp rax, [hwnd_replacement]
    jne .not_handled
    cmp r12d, VK_B
    je .bold
    cmp r12d, VK_I
    je .italic
    cmp r12d, VK_U
    jne .not_handled
    mov ecx, CFM_UNDERLINE
    jmp .toggle
.bold:
    mov ecx, CFM_BOLD
    jmp .toggle
.italic:
    mov ecx, CFM_ITALIC
.toggle:
    call toggle_selected_style
    mov eax, 1
    jmp .done
.not_handled:
    xor eax, eax
.done:
    add rsp, 40
    pop r12
    pop rbp
    ret

; ecx = one CFM/CFE style bit
toggle_selected_style:
    push rbp
    mov rbp, rsp
    push r12
    push rdi
    sub rsp, 32
    mov r12d, ecx
    lea rdi, [char_format]
    xor eax, eax
    mov ecx, 23
    rep stosd
    mov dword [char_format], 92
    mov rcx, [hwnd_replacement]
    mov edx, EM_GETCHARFORMAT
    mov r8d, SCF_SELECTION
    lea r9, [char_format]
    call SendMessageW
    mov eax, r12d
    test [char_format + 4], r12d
    jz .set_format
    test [char_format + 8], r12d
    jz .set_format
    xor eax, eax
.set_format:
    mov [rbp - 20], eax
    lea rdi, [char_format]
    xor eax, eax
    mov ecx, 23
    rep stosd
    mov dword [char_format], 92
    mov [char_format + 4], r12d
    mov eax, [rbp - 20]
    mov [char_format + 8], eax
    mov rcx, [hwnd_replacement]
    mov edx, EM_SETCHARFORMAT
    mov r8d, SCF_SELECTION
    lea r9, [char_format]
    call SendMessageW
    add rsp, 32
    pop rdi
    pop r12
    pop rbp
    ret

save_entry:
    push rbp
    mov rbp, rsp
    push r12
    push r13
    push r14
    push r15
    push rsi
    push rdi
    sub rsp, 32

    mov rcx, [hwnd_trigger]
    lea rdx, [trigger_temp]
    mov r8d, MAX_TRIGGER_CHARS + 1
    call GetWindowTextW
    test eax, eax
    jnz .have_trigger
    lea rcx, [trigger_required]
    call show_warning
    jmp .done
.have_trigger:
    mov r13d, eax
    mov rcx, [hwnd_replacement]
    lea rdx, [replacement_temp]
    mov r8d, (MAX_REPL_CHARS * 2) + 1
    call GetWindowTextW
    cmp eax, MAX_REPL_CHARS
    jbe .replacement_length_ok
    lea rcx, [replacement_too_long]
    call show_warning
    jmp .done
.replacement_length_ok:
    mov r14d, eax
    mov ecx, r14d
    call capture_replacement_styles

    mov ecx, [current_selection]
    call is_duplicate
    test eax, eax
    jz .not_duplicate
    lea rcx, [duplicate_trigger]
    call show_warning
    jmp .done

.not_duplicate:
    call backup_config
    mov r12d, [current_selection]
    cmp r12d, 0
    jl .add_new
    cmp r12d, [config_count]
    jb .store
.add_new:
    mov r12d, [config_count]
    cmp r12d, MAX_TRIGGERS
    jb .increment
    lea rcx, [too_many_triggers]
    call show_warning
    jmp .done
.increment:
    inc dword [config_count]

.store:
    lea rax, [trigger_lengths]
    mov [rax + r12 * 4], r13d
    lea rax, [replacement_lengths]
    mov [rax + r12 * 4], r14d

    imul rax, r12, TRIGGER_BYTES
    lea rdi, [trigger_texts]
    add rdi, rax
    mov r15, rdi
    xor eax, eax
    mov ecx, MAX_TRIGGER_CHARS + 1
    rep stosw
    mov rdi, r15
    lea rsi, [trigger_temp]
    mov ecx, r13d
    inc ecx
    rep movsw

    imul rax, r12, REPL_BYTES
    lea rdi, [replacement_texts]
    add rdi, rax
    mov r15, rdi
    xor eax, eax
    mov ecx, MAX_REPL_CHARS + 1
    rep stosw
    mov rdi, r15
    lea rsi, [replacement_temp]
    mov ecx, r14d
    inc ecx
    rep movsw

    imul rax, r12, STYLE_BYTES
    lea rdi, [style_bytes]
    add rdi, rax
    mov r15, rdi
    xor eax, eax
    mov ecx, STYLE_BYTES
    rep stosb
    mov rdi, r15
    lea rsi, [style_temp]
    mov ecx, r14d
    rep movsb

    call save_config
    test eax, eax
    jnz .refresh
    call restore_config
    lea rcx, [save_error]
    call show_warning
    call refresh_list
    jmp .done
.refresh:
    call refresh_list
    mov [current_selection], r12d
    mov rcx, [hwnd_list]
    mov edx, LB_SETCURSEL
    mov r8d, r12d
    xor r9d, r9d
    call SendMessageW
    call load_selected
.done:
    add rsp, 32
    pop rdi
    pop rsi
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    ret

; ecx = selection to ignore, returns eax = 1 if trigger_temp duplicates
is_duplicate:
    push rbp
    mov rbp, rsp
    push r12
    push r13
    push r14
    push rsi
    push rdi
    sub rsp, 40
    mov r14d, ecx
    xor r12d, r12d
.loop:
    cmp r12d, [config_count]
    jae .no
    cmp r12d, r14d
    je .next
    lea rax, [trigger_lengths]
    cmp [rax + r12 * 4], r13d
    jne .next
    imul rax, r12, TRIGGER_BYTES
    lea rsi, [trigger_texts]
    add rsi, rax
    lea rdi, [trigger_temp]
    mov ecx, r13d
    repe cmpsw
    je .yes
.next:
    inc r12d
    jmp .loop
.yes:
    mov eax, 1
    jmp .return
.no:
    xor eax, eax
.return:
    add rsp, 40
    pop rdi
    pop rsi
    pop r14
    pop r13
    pop r12
    pop rbp
    ret

delete_entry:
    push rbp
    mov rbp, rsp
    push r12
    push r13
    push rsi
    push rdi
    sub rsp, 32
    mov r12d, [current_selection]
    cmp r12d, 0
    jl .done
    cmp r12d, [config_count]
    jae .done
    call backup_config
    mov r13d, r12d
.shift:
    mov eax, [config_count]
    dec eax
    cmp r13d, eax
    jae .decrement
    lea rax, [trigger_lengths]
    mov edx, [rax + r13 * 4 + 4]
    mov [rax + r13 * 4], edx
    lea rax, [replacement_lengths]
    mov edx, [rax + r13 * 4 + 4]
    mov [rax + r13 * 4], edx

    mov eax, r13d
    imul rax, TRIGGER_BYTES
    lea rdi, [trigger_texts]
    add rdi, rax
    lea rsi, [rdi + TRIGGER_BYTES]
    mov ecx, MAX_TRIGGER_CHARS + 1
    rep movsw

    mov eax, r13d
    imul rax, REPL_BYTES
    lea rdi, [replacement_texts]
    add rdi, rax
    lea rsi, [rdi + REPL_BYTES]
    mov ecx, MAX_REPL_CHARS + 1
    rep movsw

    mov eax, r13d
    imul rax, STYLE_BYTES
    lea rdi, [style_bytes]
    add rdi, rax
    lea rsi, [rdi + STYLE_BYTES]
    mov ecx, STYLE_BYTES
    rep movsb
    inc r13d
    jmp .shift

.decrement:
    dec dword [config_count]
    mov eax, [config_count]
    lea rdx, [trigger_lengths]
    mov dword [rdx + rax * 4], 0
    lea rdx, [replacement_lengths]
    mov dword [rdx + rax * 4], 0
    imul rdx, rax, TRIGGER_BYTES
    lea rdi, [trigger_texts]
    add rdi, rdx
    xor eax, eax
    mov ecx, MAX_TRIGGER_CHARS + 1
    rep stosw
    mov eax, [config_count]
    imul rdx, rax, REPL_BYTES
    lea rdi, [replacement_texts]
    add rdi, rdx
    xor eax, eax
    mov ecx, MAX_REPL_CHARS + 1
    rep stosw
    mov eax, [config_count]
    imul rdx, rax, STYLE_BYTES
    lea rdi, [style_bytes]
    add rdi, rdx
    xor eax, eax
    mov ecx, STYLE_BYTES
    rep stosb
    call save_config
    test eax, eax
    jnz .refresh
    call restore_config
    lea rcx, [save_error]
    call show_warning
.refresh:
    call refresh_list
.done:
    add rsp, 32
    pop rdi
    pop rsi
    pop r13
    pop r12
    pop rbp
    ret

show_warning:
    push rbp
    mov rbp, rsp
    sub rsp, 32
    mov rdx, rcx
    mov rcx, [hwnd_main]
    lea r8, [error_title]
    mov r9d, MB_OK | MB_ICONWARNING
    call MessageBoxW
    leave
    ret

; ---------------------------------------------------------------------------
; Tray icon and menu
; ---------------------------------------------------------------------------
tray_add:
    push rbp
    mov rbp, rsp
    push rdi
    sub rsp, 40
    lea rdi, [notify_data]
    xor eax, eax
    mov ecx, 122
    rep stosq
    mov dword [notify_data], 976
    mov rax, [hwnd_main]
    mov [notify_data + 8], rax
    mov dword [notify_data + 16], 1
    mov dword [notify_data + 20], NIF_MESSAGE | NIF_ICON | NIF_TIP
    mov dword [notify_data + 24], WM_TRAY
    xor ecx, ecx
    mov edx, 32512
    call LoadIconW
    mov [notify_data + 32], rax
    lea rcx, [notify_data + 40]
    lea rdx, [tray_tip]
    call copy_wstr
    mov ecx, NIM_ADD
    lea rdx, [notify_data]
    call Shell_NotifyIconW
    add rsp, 40
    pop rdi
    pop rbp
    ret

tray_delete:
    push rbp
    mov rbp, rsp
    sub rsp, 32
    cmp qword [hwnd_main], 0
    je .done
    mov dword [notify_data], 976
    mov rax, [hwnd_main]
    mov [notify_data + 8], rax
    mov dword [notify_data + 16], 1
    mov ecx, NIM_DELETE
    lea rdx, [notify_data]
    call Shell_NotifyIconW
.done:
    leave
    ret

show_tray_menu:
    push rbp
    mov rbp, rsp
    push r12
    sub rsp, 56
    call CreatePopupMenu
    test rax, rax
    jz .done
    mov r12, rax
    mov rcx, r12
    mov edx, MF_STRING
    mov r8d, ID_TRAY_EDIT
    lea r9, [tray_edit_text]
    call AppendMenuW
    mov rcx, r12
    mov edx, MF_STRING
    mov r8d, ID_TRAY_EXIT
    lea r9, [tray_exit_text]
    call AppendMenuW
    lea rcx, [cursor_point]
    call GetCursorPos
    mov rcx, [hwnd_main]
    call SetForegroundWindow
    mov rcx, r12
    mov edx, TPM_RIGHTBUTTON | TPM_RETURNCMD
    mov r8d, [cursor_point]
    mov r9d, [cursor_point + 4]
    mov qword [rsp + 32], 0
    mov rax, [hwnd_main]
    mov [rsp + 40], rax
    mov qword [rsp + 48], 0
    call TrackPopupMenu
    cmp eax, ID_TRAY_EDIT
    jne .check_exit
    call show_editor
    jmp .destroy_menu
.check_exit:
    cmp eax, ID_TRAY_EXIT
    jne .destroy_menu
    xor ecx, ecx
    call PostQuitMessage
.destroy_menu:
    mov rcx, r12
    call DestroyMenu
.done:
    add rsp, 56
    pop r12
    pop rbp
    ret

; ---------------------------------------------------------------------------
; Keyboard hook, suffix matching, and Unicode injection
; ---------------------------------------------------------------------------
mouse_proc:
    push rbp
    mov rbp, rsp
    sub rsp, 64
    mov [rbp - 8], rcx
    mov [rbp - 16], rdx
    mov [rbp - 24], r8
    test ecx, ecx
    js .next
    cmp edx, WM_LBUTTONDOWN
    je .reset
    cmp edx, WM_RBUTTONDOWN
    je .reset
    cmp edx, WM_MBUTTONDOWN
    je .reset
    cmp edx, WM_XBUTTONDOWN
    jne .next
.reset:
    mov dword [typed_length], 0
.next:
    xor ecx, ecx
    mov rdx, [rbp - 8]
    mov r8, [rbp - 16]
    mov r9, [rbp - 24]
    call CallNextHookEx
    leave
    ret

initialize_key_state:
    push rbp
    mov rbp, rsp
    push rdi
    sub rsp, 40
    lea rdi, [key_state]
    xor eax, eax
    mov ecx, 32
    rep stosq
    mov ecx, VK_CAPITAL
    call GetKeyState
    and al, 1
    mov [key_state + VK_CAPITAL], al
    mov ecx, VK_NUMLOCK
    call GetKeyState
    and al, 1
    mov [key_state + VK_NUMLOCK], al
    mov ecx, VK_SCROLL
    call GetKeyState
    and al, 1
    mov [key_state + VK_SCROLL], al
    add rsp, 40
    pop rdi
    pop rbp
    ret

; ecx = virtual key code
update_key_down:
    cmp ecx, 255
    ja .done
    lea rdx, [key_state]
    mov al, [rdx + rcx]
    or byte [rdx + rcx], 0x80
    test al, 0x80
    jnz sync_modifier_state
    cmp ecx, VK_CAPITAL
    je .toggle
    cmp ecx, VK_NUMLOCK
    je .toggle
    cmp ecx, VK_SCROLL
    jne sync_modifier_state
.toggle:
    xor byte [rdx + rcx], 1
    jmp sync_modifier_state
.done:
    ret

; ecx = virtual key code
update_key_up:
    cmp ecx, 255
    ja .done
    lea rdx, [key_state]
    and byte [rdx + rcx], 0x7F
    jmp sync_modifier_state
.done:
    ret

; Recompute generic modifier state after a left/right modifier event.
sync_modifier_state:
    cmp ecx, VK_LSHIFT
    jb .done
    cmp ecx, VK_RSHIFT
    jbe .shift
    cmp ecx, VK_LCONTROL
    jb .done
    cmp ecx, VK_RCONTROL
    jbe .control
    cmp ecx, VK_LMENU
    jb .done
    cmp ecx, VK_RMENU
    jbe .menu
.done:
    ret
.shift:
    and byte [key_state + VK_SHIFT], 0x7F
    mov al, [key_state + VK_LSHIFT]
    or al, [key_state + VK_RSHIFT]
    test al, 0x80
    jz .done
    or byte [key_state + VK_SHIFT], 0x80
    ret
.control:
    and byte [key_state + VK_CONTROL], 0x7F
    mov al, [key_state + VK_LCONTROL]
    or al, [key_state + VK_RCONTROL]
    test al, 0x80
    jz .done
    or byte [key_state + VK_CONTROL], 0x80
    ret
.menu:
    and byte [key_state + VK_MENU], 0x7F
    mov al, [key_state + VK_LMENU]
    or al, [key_state + VK_RMENU]
    test al, 0x80
    jz .done
    or byte [key_state + VK_MENU], 0x80
    ret

keyboard_proc:
    push rbp
    mov rbp, rsp
    sub rsp, 400
    mov [rbp - 8], rcx
    mov [rbp - 16], rdx
    mov [rbp - 24], r8
    test ecx, ecx
    js .next
    cmp edx, WM_KEYDOWN
    je .key_down_event
    cmp edx, WM_SYSKEYDOWN
    je .key_down_event
    cmp edx, WM_KEYUP
    je .key_up_event
    cmp edx, WM_SYSKEYUP
    jne .next
.key_up_event:
    mov dword [rbp - 48], 0
    jmp .keyboard_event
.key_down_event:
    mov dword [rbp - 48], 1
.keyboard_event:
    cmp dword [is_injecting], 0
    jne .next
    mov rax, [rbp - 24]
    test dword [rax + 8], LLKHF_INJECTED
    jz .not_external_input
    mov dword [typed_length], 0
    jmp .next
.not_external_input:
    mov rax, [rbp - 24]
    mov eax, [rax]
    mov [rbp - 32], eax
    mov ecx, eax
    cmp dword [rbp - 48], 0
    jne .update_down
    call update_key_up
    jmp .next
.update_down:
    call update_key_down
    call GetForegroundWindow
    cmp rax, [hwnd_main]
    jne .check_foreground
    mov ecx, [rbp - 32]
    call handle_editor_shortcut
    test eax, eax
    jz .reset_next
    mov dword [typed_length], 0
    mov eax, 1
    jmp .return
.check_foreground:
    cmp rax, [last_foreground]
    je .same_foreground
    mov [last_foreground], rax
    mov dword [typed_length], 0
.same_foreground:
    mov eax, [rbp - 32]
    cmp eax, VK_RETURN
    jne .not_enter
    test byte [key_state + VK_SHIFT], 0x80
    jnz .enter_no_match
    test byte [key_state + VK_CONTROL], 0x80
    jnz .enter_no_match
    test byte [key_state + VK_MENU], 0x80
    jnz .enter_no_match
    call find_matching_trigger
    cmp eax, -1
    je .enter_no_match
    mov ecx, eax
    call expand_trigger
    test eax, eax
    jz .enter_no_match
    mov dword [typed_length], 0
    mov eax, 1
    jmp .return
.enter_no_match:
    mov dword [typed_length], 0
    jmp .next

.not_enter:
    cmp eax, VK_BACK
    jne .not_backspace
    cmp dword [typed_length], 0
    je .next
    dec dword [typed_length]
    jmp .next

.not_backspace:
    cmp eax, VK_SHIFT
    je .next
    cmp eax, VK_CONTROL
    je .next
    cmp eax, VK_MENU
    je .next
    cmp eax, VK_CAPITAL
    je .next
    cmp eax, VK_NUMLOCK
    je .next
    cmp eax, VK_SCROLL
    je .next
    cmp eax, VK_LSHIFT
    jb .check_windows_keys
    cmp eax, VK_RMENU
    jbe .next
.check_windows_keys:
    cmp eax, VK_LWIN
    je .reset_next
    cmp eax, VK_RWIN
    je .reset_next
    cmp eax, VK_TAB
    je .reset_next
    cmp eax, VK_ESCAPE
    je .reset_next
    cmp eax, VK_PRIOR
    jb .check_delete
    cmp eax, VK_DOWN
    jbe .reset_next
.check_delete:
    cmp eax, VK_DELETE
    je .reset_next

    test byte [key_state + VK_RMENU], 0x80
    jnz .translate
    test byte [key_state + VK_CONTROL], 0x80
    jnz .reset_next
    test byte [key_state + VK_MENU], 0x80
    jnz .reset_next

.translate:
    call GetForegroundWindow
    mov rcx, rax
    xor edx, edx
    call GetWindowThreadProcessId
    mov ecx, eax
    call GetKeyboardLayout
    mov [rbp - 40], rax
    mov eax, [rbp - 32]
    mov rcx, [rbp - 24]
    mov edx, [rcx + 4]
    mov ecx, eax
    lea r8, [key_state]
    lea r9, [rbp - 64]
    mov qword [rsp + 32], 4
    mov qword [rsp + 40], 4
    mov rax, [rbp - 40]
    mov [rsp + 48], rax
    call ToUnicodeEx
    test eax, eax
    jle .next
    cmp eax, 4
    jbe .append_chars
    mov eax, 4
.append_chars:
    mov [rbp - 36], eax
    mov dword [rbp - 44], 0
.append_loop:
    mov ecx, [rbp - 44]
    cmp ecx, [rbp - 36]
    jae .next
    movzx edx, word [rbp + rcx * 2 - 64]
    mov ecx, edx
    call append_typed_char
    inc dword [rbp - 44]
    jmp .append_loop

.reset_next:
    mov dword [typed_length], 0
.next:
    xor ecx, ecx
    mov rdx, [rbp - 8]
    mov r8, [rbp - 16]
    mov r9, [rbp - 24]
    call CallNextHookEx
.return:
    leave
    ret

; ecx = UTF-16 code unit
append_typed_char:
    push rsi
    push rdi
    mov eax, [typed_length]
    cmp eax, TYPED_CAPACITY
    jb .store
    lea rsi, [typed_buffer + 2]
    lea rdi, [typed_buffer]
    push rcx
    mov ecx, TYPED_CAPACITY - 1
    rep movsw
    pop rcx
    mov eax, TYPED_CAPACITY - 1
    mov [typed_length], eax
.store:
    lea rdx, [typed_buffer]
    mov [rdx + rax * 2], cx
    inc dword [typed_length]
    pop rdi
    pop rsi
    ret

; Returns eax = index of the longest trigger that is a suffix, or -1.
find_matching_trigger:
    push rbp
    mov rbp, rsp
    push r12
    push r13
    push r14
    push r15
    push rsi
    push rdi
    sub rsp, 32
    mov r12d, -1
    xor r13d, r13d
    xor r14d, r14d
.candidate:
    cmp r14d, [config_count]
    jae .done
    lea rax, [trigger_lengths]
    mov r15d, [rax + r14 * 4]
    cmp r15d, r13d
    jbe .next
    cmp r15d, [typed_length]
    ja .next
    mov eax, [typed_length]
    sub eax, r15d
    lea rsi, [typed_buffer]
    lea rsi, [rsi + rax * 2]
    imul rax, r14, TRIGGER_BYTES
    lea rdi, [trigger_texts]
    add rdi, rax
    mov ecx, r15d
    repe cmpsw
    jne .next
    mov r12d, r14d
    mov r13d, r15d
.next:
    inc r14d
    jmp .candidate
.done:
    mov eax, r12d
    add rsp, 32
    pop rdi
    pop rsi
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    ret

; ecx = trigger index, builds a NUL-terminated RTF document.
build_rtf:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    push rsi
    push rdi
    sub rsp, 40
    mov r12d, ecx
    lea rax, [replacement_lengths]
    mov r13d, [rax + r12 * 4]
    imul rax, r12, REPL_BYTES
    lea r14, [replacement_texts]
    add r14, rax
    imul rax, r12, STYLE_BYTES
    lea r15, [style_bytes]
    add r15, rax
    lea rdi, [rtf_buffer]
    lea rsi, [rtf_prefix]
    call copy_ascii_fragment
    xor ebx, ebx
.character:
    test r13d, r13d
    jz .finish
    movzx r12d, byte [r15]
    mov eax, r12d
    xor eax, ebx
    test eax, CFM_BOLD
    jz .italic_change
    test r12d, CFM_BOLD
    jz .bold_off
    lea rsi, [rtf_b_on]
    jmp .copy_bold
.bold_off:
    lea rsi, [rtf_b_off]
.copy_bold:
    call copy_ascii_fragment
.italic_change:
    mov eax, r12d
    xor eax, ebx
    test eax, CFM_ITALIC
    jz .underline_change
    test r12d, CFM_ITALIC
    jz .italic_off
    lea rsi, [rtf_i_on]
    jmp .copy_italic
.italic_off:
    lea rsi, [rtf_i_off]
.copy_italic:
    call copy_ascii_fragment
.underline_change:
    mov eax, r12d
    xor eax, ebx
    test eax, CFM_UNDERLINE
    jz .style_ready
    test r12d, CFM_UNDERLINE
    jz .underline_off
    lea rsi, [rtf_u_on]
    jmp .copy_underline
.underline_off:
    lea rsi, [rtf_u_off]
.copy_underline:
    call copy_ascii_fragment
.style_ready:
    mov ebx, r12d
    movzx eax, word [r14]
    cmp eax, 13
    je .carriage_return
    cmp eax, 10
    je .paragraph
    cmp eax, 9
    je .tab
    cmp eax, 0x20
    jb .unicode
    cmp eax, 0x7E
    ja .unicode
    cmp eax, '\'
    je .escaped_ascii
    cmp eax, '{'
    je .escaped_ascii
    cmp eax, '}'
    je .escaped_ascii
    stosb
    jmp .next_character
.escaped_ascii:
    mov byte [rdi], '\'
    inc rdi
    stosb
    jmp .next_character
.carriage_return:
    cmp r13d, 1
    jbe .paragraph
    cmp word [r14 + 2], 10
    jne .paragraph
    add r14, 2
    inc r15
    dec r13d
.paragraph:
    lea rsi, [rtf_par]
    call copy_ascii_fragment
    jmp .next_character
.tab:
    lea rsi, [rtf_tab]
    call copy_ascii_fragment
    jmp .next_character
.unicode:
    mov byte [rdi], '\'
    mov byte [rdi + 1], 'u'
    add rdi, 2
    call append_signed_unicode
    mov byte [rdi], '?'
    inc rdi
.next_character:
    add r14, 2
    inc r15
    dec r13d
    jmp .character
.finish:
    lea rsi, [rtf_suffix]
    call copy_ascii_fragment
    mov byte [rdi], 0
    inc rdi
    lea rax, [rtf_buffer]
    sub rdi, rax
    mov [rtf_length], edi
    mov eax, 1
    add rsp, 40
    pop rdi
    pop rsi
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; Copies a NUL-terminated ASCII fragment from rsi to rdi, excluding the NUL.
copy_ascii_fragment:
.copy:
    lodsb
    test al, al
    jz .done
    stosb
    jmp .copy
.done:
    ret

; Appends the signed decimal representation of UTF-16 code unit ax.
append_signed_unicode:
    push rbx
    movsx eax, ax
    test eax, eax
    jns .positive
    mov byte [rdi], '-'
    inc rdi
    neg eax
.positive:
    mov ebx, 10
    xor ecx, ecx
.convert:
    xor edx, edx
    div ebx
    push rdx
    inc ecx
    test eax, eax
    jnz .convert
.write:
    pop rdx
    add dl, '0'
    mov [rdi], dl
    inc rdi
    loop .write
    pop rbx
    ret

; ecx = trigger index, replaces the clipboard with RTF and Unicode text.
set_clipboard_for_trigger:
    push rbp
    mov rbp, rsp
    push r12
    push r13
    push r14
    push r15
    push rsi
    push rdi
    sub rsp, 48
    mov dword [rbp - 52], 0
    mov r14d, ecx
    xor r12d, r12d
    xor r13d, r13d
    xor r15d, r15d
    mov ecx, r14d
    call build_rtf
    test eax, eax
    jz .cleanup

    lea rax, [replacement_lengths]
    mov eax, [rax + r14 * 4]
    inc eax
    shl eax, 1
    mov ecx, GMEM_MOVEABLE
    mov edx, eax
    call GlobalAlloc
    mov r12, rax
    test rax, rax
    jz .cleanup
    mov rcx, r12
    call GlobalLock
    test rax, rax
    jz .cleanup
    mov rdi, rax
    imul rax, r14, REPL_BYTES
    lea rsi, [replacement_texts]
    add rsi, rax
    lea rax, [replacement_lengths]
    mov ecx, [rax + r14 * 4]
    inc ecx
    rep movsw
    mov rcx, r12
    call GlobalUnlock

    mov ecx, GMEM_MOVEABLE
    mov edx, [rtf_length]
    call GlobalAlloc
    mov r13, rax
    test rax, rax
    jz .cleanup
    mov rcx, r13
    call GlobalLock
    test rax, rax
    jz .cleanup
    mov rdi, rax
    lea rsi, [rtf_buffer]
    mov ecx, [rtf_length]
    rep movsb
    mov rcx, r13
    call GlobalUnlock

    mov rcx, [hwnd_main]
    call OpenClipboard
    test eax, eax
    jz .cleanup
    mov r15d, 1
    call EmptyClipboard
    test eax, eax
    jz .cleanup
    mov ecx, [rtf_clipboard_format]
    mov rdx, r13
    call SetClipboardData
    test rax, rax
    jz .cleanup
    xor r13d, r13d
    mov ecx, CF_UNICODETEXT
    mov rdx, r12
    call SetClipboardData
    test rax, rax
    jz .cleanup
    xor r12d, r12d
    mov dword [rbp - 52], 1
.cleanup:
    test r15d, r15d
    jz .free_rtf
    call CloseClipboard
.free_rtf:
    test r13, r13
    jz .free_unicode
    mov rcx, r13
    call GlobalFree
.free_unicode:
    test r12, r12
    jz .result
    mov rcx, r12
    call GlobalFree
.result:
    mov eax, [rbp - 52]
    add rsp, 48
    pop rdi
    pop rsi
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    ret

; ecx = trigger index
expand_trigger:
    push rbp
    mov rbp, rsp
    push r12
    push r13
    push r14
    push r15
    push rdi
    sub rsp, 40
    mov r14d, ecx
    call set_clipboard_for_trigger
    test eax, eax
    jz .failure
    xor r12d, r12d
    lea rdi, [input_buffer]
    lea rax, [trigger_lengths]
    mov r13d, [rax + r14 * 4]
    imul rax, r14, TRIGGER_BYTES
    lea r15, [trigger_texts]
    add r15, rax
    xor r11d, r11d
.count_backspaces:
    test r13d, r13d
    jz .backspace_counted
    movzx eax, word [r15]
    cmp eax, 0xD800
    jb .single_code_unit
    cmp eax, 0xDBFF
    ja .single_code_unit
    cmp r13d, 1
    jbe .single_code_unit
    movzx eax, word [r15 + 2]
    cmp eax, 0xDC00
    jb .single_code_unit
    cmp eax, 0xDFFF
    ja .single_code_unit
    add r15, 4
    sub r13d, 2
    inc r11d
    jmp .count_backspaces
.single_code_unit:
    add r15, 2
    dec r13d
    inc r11d
    jmp .count_backspaces
.backspace_counted:
    mov r13d, r11d

.backspaces:
    test r13d, r13d
    jz .replacement_setup
    mov qword [rdi], INPUT_KEYBOARD
    mov qword [rdi + 8], VK_BACK
    mov qword [rdi + 16], 0
    mov qword [rdi + 24], 0
    mov qword [rdi + 32], 0
    add rdi, INPUT_SIZE
    inc r12d
    mov qword [rdi], INPUT_KEYBOARD
    mov qword [rdi + 8], VK_BACK
    mov dword [rdi + 12], KEYEVENTF_KEYUP
    mov qword [rdi + 16], 0
    mov qword [rdi + 24], 0
    mov qword [rdi + 32], 0
    add rdi, INPUT_SIZE
    inc r12d
    dec r13d
    jmp .backspaces

.replacement_setup:
    mov qword [rdi], INPUT_KEYBOARD
    mov qword [rdi + 8], VK_CONTROL
    mov qword [rdi + 16], 0
    mov qword [rdi + 24], 0
    mov qword [rdi + 32], 0
    add rdi, INPUT_SIZE
    inc r12d
    mov qword [rdi], INPUT_KEYBOARD
    mov qword [rdi + 8], 0x56
    mov qword [rdi + 16], 0
    mov qword [rdi + 24], 0
    mov qword [rdi + 32], 0
    add rdi, INPUT_SIZE
    inc r12d
    mov qword [rdi], INPUT_KEYBOARD
    mov qword [rdi + 8], 0x56
    mov dword [rdi + 12], KEYEVENTF_KEYUP
    mov qword [rdi + 16], 0
    mov qword [rdi + 24], 0
    mov qword [rdi + 32], 0
    add rdi, INPUT_SIZE
    inc r12d
    mov qword [rdi], INPUT_KEYBOARD
    mov qword [rdi + 8], VK_CONTROL
    mov dword [rdi + 12], KEYEVENTF_KEYUP
    mov qword [rdi + 16], 0
    mov qword [rdi + 24], 0
    mov qword [rdi + 32], 0
    add rdi, INPUT_SIZE
    inc r12d
.send:
    mov dword [is_injecting], 1
    mov ecx, r12d
    lea rdx, [input_buffer]
    mov r8d, INPUT_SIZE
    call SendInput
    test eax, eax
    jz .send_failed
    mov r13d, eax
.retry_remaining:
    cmp r13d, r12d
    jae .send_complete
    mov ecx, r12d
    sub ecx, r13d
    imul rax, r13, INPUT_SIZE
    lea rdx, [input_buffer]
    add rdx, rax
    mov r8d, INPUT_SIZE
    call SendInput
    test eax, eax
    jz .release_partial_keys
    add r13d, eax
    jmp .retry_remaining
.release_partial_keys:
    lea rdi, [input_buffer]
    mov qword [rdi], INPUT_KEYBOARD
    mov qword [rdi + 8], VK_BACK
    mov dword [rdi + 12], KEYEVENTF_KEYUP
    mov qword [rdi + 16], 0
    mov qword [rdi + 24], 0
    mov qword [rdi + 32], 0
    add rdi, INPUT_SIZE
    mov qword [rdi], INPUT_KEYBOARD
    mov qword [rdi + 8], 0x56
    mov dword [rdi + 12], KEYEVENTF_KEYUP
    mov qword [rdi + 16], 0
    mov qword [rdi + 24], 0
    mov qword [rdi + 32], 0
    add rdi, INPUT_SIZE
    mov qword [rdi], INPUT_KEYBOARD
    mov qword [rdi + 8], VK_CONTROL
    mov dword [rdi + 12], KEYEVENTF_KEYUP
    mov qword [rdi + 16], 0
    mov qword [rdi + 24], 0
    mov qword [rdi + 32], 0
    xor r14d, r14d
    mov r15d, 3
.retry_key_releases:
    mov ecx, 3
    sub ecx, r14d
    imul rax, r14, INPUT_SIZE
    lea rdx, [input_buffer]
    add rdx, rax
    mov r8d, INPUT_SIZE
    call SendInput
    add r14d, eax
    cmp r14d, 3
    jae .key_releases_done
    dec r15d
    jnz .retry_key_releases
.key_releases_done:
    mov dword [is_injecting], 0
    mov eax, 1
    jmp .return
.send_failed:
    mov dword [is_injecting], 0
    jmp .failure
.send_complete:
    mov dword [is_injecting], 0
    mov eax, 1
    jmp .return
.failure:
    xor eax, eax
.return:
    add rsp, 40
    pop rdi
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbp
    ret

; ---------------------------------------------------------------------------
; Fixed-size, versioned configuration
; ---------------------------------------------------------------------------
init_paths:
    push rbp
    mov rbp, rsp
    sub rsp, 32
    lea rcx, [appdata_name]
    lea rdx, [config_dir]
    mov r8d, 980
    call GetEnvironmentVariableW
    test eax, eax
    jz .fallback
    cmp eax, 980
    jae .fallback
    jmp .append_dir
.fallback:
    lea rcx, [config_dir]
    lea rdx, [dot_path]
    call copy_wstr
.append_dir:
    lea rcx, [config_dir]
    lea rdx, [app_dir_suffix]
    call append_wstr
    lea rcx, [config_dir]
    xor edx, edx
    call CreateDirectoryW

    lea rcx, [config_path]
    lea rdx, [config_dir]
    call copy_wstr
    lea rcx, [config_path]
    lea rdx, [config_suffix]
    call append_wstr

    lea rcx, [temp_path]
    lea rdx, [config_dir]
    call copy_wstr
    lea rcx, [temp_path]
    lea rdx, [temp_suffix]
    call append_wstr
    leave
    ret

reset_config:
    push rdi
    lea rdi, [config_blob]
    xor eax, eax
    mov ecx, CONFIG_SIZE / 8
    rep stosq
    mov dword [config_magic], 0x31475254
    mov dword [config_version], 2
    pop rdi
    ret

backup_config:
    push rsi
    push rdi
    lea rsi, [config_blob]
    lea rdi, [config_backup]
    mov ecx, CONFIG_SIZE / 8
    rep movsq
    pop rdi
    pop rsi
    ret

restore_config:
    push rsi
    push rdi
    lea rsi, [config_backup]
    lea rdi, [config_blob]
    mov ecx, CONFIG_SIZE / 8
    rep movsq
    pop rdi
    pop rsi
    ret

load_config:
    push rbp
    mov rbp, rsp
    push r12
    push r13
    sub rsp, 64
    call reset_config
    lea rcx, [config_path]
    mov edx, GENERIC_READ
    mov r8d, FILE_SHARE_READ
    xor r9d, r9d
    mov qword [rsp + 32], OPEN_EXISTING
    mov qword [rsp + 40], FILE_ATTRIBUTE_NORMAL
    mov qword [rsp + 48], 0
    call CreateFileW
    cmp rax, INVALID_HANDLE_VALUE
    je .done
    mov r12, rax
    mov rcx, r12
    lea rdx, [config_blob]
    mov r8d, CONFIG_SIZE
    lea r9, [bytes_transferred]
    mov qword [rsp + 32], 0
    call ReadFile
    mov r13d, eax
    mov rcx, r12
    call CloseHandle
    test r13d, r13d
    jz .invalid
    cmp dword [config_magic], 0x31475254
    jne .invalid
    cmp dword [bytes_transferred], CONFIG_SIZE
    je .version_two
    cmp dword [bytes_transferred], OLD_CONFIG_SIZE
    jne .invalid
    cmp dword [config_version], 1
    jne .invalid
    mov dword [config_version], 2
    jmp .validate_header
.version_two:
    cmp dword [config_version], 2
    jne .invalid
.validate_header:
    cmp dword [config_count], MAX_TRIGGERS
    ja .invalid
    xor r12d, r12d
.validate:
    cmp r12d, [config_count]
    jae .done
    lea rax, [trigger_lengths]
    mov eax, [rax + r12 * 4]
    test eax, eax
    jz .invalid
    cmp eax, MAX_TRIGGER_CHARS
    ja .invalid
    mov edx, eax
    imul rax, r12, TRIGGER_BYTES
    lea rcx, [trigger_texts]
    add rcx, rax
    cmp word [rcx + rdx * 2], 0
    jne .invalid
    lea rax, [replacement_lengths]
    mov edx, [rax + r12 * 4]
    cmp edx, MAX_REPL_CHARS
    ja .invalid
    imul rax, r12, REPL_BYTES
    lea rcx, [replacement_texts]
    add rcx, rax
    cmp word [rcx + rdx * 2], 0
    jne .invalid
    mov [rbp - 20], edx
    imul rax, r12, STYLE_BYTES
    lea rcx, [style_bytes]
    add rcx, rax
    xor eax, eax
.validate_styles:
    cmp eax, [rbp - 20]
    jae .styles_valid
    test byte [rcx + rax], 0xF8
    jnz .invalid
    inc eax
    jmp .validate_styles
.styles_valid:
    inc r12d
    jmp .validate
.invalid:
    call reset_config
.done:
    add rsp, 64
    pop r13
    pop r12
    pop rbp
    ret

; Returns eax = nonzero on success.
save_config:
    push rbp
    mov rbp, rsp
    push r12
    push r13
    sub rsp, 64
    mov dword [config_magic], 0x31475254
    mov dword [config_version], 2
    lea rcx, [temp_path]
    mov edx, GENERIC_WRITE
    xor r8d, r8d
    xor r9d, r9d
    mov qword [rsp + 32], CREATE_ALWAYS
    mov qword [rsp + 40], FILE_ATTRIBUTE_NORMAL
    mov qword [rsp + 48], 0
    call CreateFileW
    cmp rax, INVALID_HANDLE_VALUE
    je .failure
    mov r12, rax
    mov rcx, r12
    lea rdx, [config_blob]
    mov r8d, CONFIG_SIZE
    lea r9, [bytes_transferred]
    mov qword [rsp + 32], 0
    call WriteFile
    mov r13d, eax
    mov rcx, r12
    call FlushFileBuffers
    mov rcx, r12
    call CloseHandle
    test r13d, r13d
    jz .failure
    cmp dword [bytes_transferred], CONFIG_SIZE
    jne .failure
    lea rcx, [temp_path]
    lea rdx, [config_path]
    mov r8d, MOVEFILE_REPLACE_EXISTING | MOVEFILE_WRITE_THROUGH
    call MoveFileExW
    jmp .done
.failure:
    xor eax, eax
.done:
    add rsp, 64
    pop r13
    pop r12
    pop rbp
    ret

; rcx = destination, rdx = source
copy_wstr:
    mov ax, [rdx]
    mov [rcx], ax
    add rdx, 2
    add rcx, 2
    test ax, ax
    jnz copy_wstr
    ret

; rcx = destination string, rdx = suffix
append_wstr:
.seek:
    cmp word [rcx], 0
    je .copy
    add rcx, 2
    jmp .seek
.copy:
    jmp copy_wstr
