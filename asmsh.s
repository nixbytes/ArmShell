// ASM Shell

.section .data 
    prompt: .ascii "\n> "
    prompt_len: .word 3
    buffer: .fill 100, 1, 0 // reserve 100 bytes for prompt
    
.section .text
.global _start

_start:
    // Start the main shell loop
main_loop:
    bl display_prompt
    bl read_input
    // Check if input was successful (r0 is number of bytes read)
    cmp r0, #0
    ble main_loop        // If 0 bytes read (like EOF), exit or loop
    
    bl execute_command
    b main_loop

display_prompt:
    // Print the prompt to stdout
    mov r0, #1              // File descriptor 1 (stdout)
    ldr r1, =prompt        // Load address of prompt
    ldr r2, =prompt_len    // Load address of the length word
    ldr r2, [r2]           // Dereference r2 to get the actual value (3)
    mov r7, #4              // syscall number for sys_write (ARM 32-bit is 4)
    swi 0                   // software interrupt (syscall)
    ret

read_input:
    // Read input from stdin into buffer
    mov r0, #0              // File descriptor 0 (stdin)
    ldr r1, =buffer         // Load address of our buffer
    mov r2, #100            // Max bytes to read
    mov r7, #3              // syscall number for sys_read (ARM 32-bit is 3)
    swi 0                   // software interrupt (syscall)
    ret

execute_command:
    // For now, we will just demonstrate the FORK logic.
    mov r7, #291            // syscall number for sys_fork (ARM 32-bit is 291)
    swi 0                   // software interrupt (syscall)

    // After fork, r0 contains: 0 if child, PID if parent
    cmp r0, #0
    beq child_process
    b   parent_process

child_process:
    // Child process logic: currently just exits
    mov r7, #1           // syscall number for sys_exit
    mov r0, #0           // exit status 0
    swi 0

parent_process:
    // Parent process logic: wait for child to finish
    mov r7, #129         // syscall number for sys_wait (ARM 32-bit is 129)
    swi 0
    b main_loop
