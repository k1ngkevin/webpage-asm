%include "constants.inc"
%include "syscalls.inc"

request_buffer_len equ 4096

section .bss
request_buffer: resb request_buffer_len

section .data

msg db "Server Running", 10
msg_len equ $ - msg
error_msg db "An unexpected error occured", 10
error_msg_len equ $ - error_msg

response:
    db "HTTP/1.1 200 OK", 13, 10
    db "Content-Type: text/html", 13, 10
    db "Connection: close", 13, 10
    db 13, 10
    db "<!DOCTYPE html>"
    db "<html>"
    db "<head>"
    db "<title>NASM Web Server</title>"
    db "</head>"
    db "<body>"
    db "<h1>Hello from NASM!</h1>"
    db "<p>This webpage is being served from an assembly program.</p>"
    db "</body>"
    db "</html>"

response_len equ $ - response

servaddr:
  istruc sockaddr_in
    at sockaddr_in.sin_family, dw AF_INET
    at sockaddr_in.sin_port, dw 0xB80B ; port 3000
    at sockaddr_in.sin_addr, dw INADDR_ANY
    at sockaddr_in.sin_zero, dq 0
  iend


section .text
global _start

_start:
  SYSCALL3 SYS_SOCKET, AF_INET, SOCK_STREAM, 0
  test rax, rax
  js error
  mov r12, rax

  SYSCALL3 SYS_BIND, r12, servaddr, sockaddr_in_size
  test rax, rax
  js error_and_close

  SYSCALL2 SYS_LISTEN, r12, 10
  test rax, rax
  js error_and_close

  SYSCALL3 SYS_WRITE, 1, msg, msg_len

  server_loop:
    SYSCALL3 SYS_ACCEPT, r12, 0, 0
    test rax, rax
    js error_and_close
    mov r13, rax

    SYSCALL3 SYS_READ, r13, request_buffer, request_buffer_len

    SYSCALL3 SYS_WRITE, r13, response, response_len
    SYSCALL1 SYS_CLOSE, r13

    jmp server_loop

  SYSCALL1 SYS_EXIT, EXIT_SUCCESS

error_and_close:
  SYSCALL3 SYS_WRITE, 1, error_msg, error_msg_len
  SYSCALL1 SYS_CLOSE, r12
  jmp error

error:
  SYSCALL3 SYS_WRITE, 1, error_msg, error_msg_len
  SYSCALL1 SYS_EXIT, EXIT_FAILURE
