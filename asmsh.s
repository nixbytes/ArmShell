// ASM Shell - An educational project to understand ARM 32-bit Linux syscalls.

.section .data 
    // .section .data is used for initialized data.
    // These variables are stored in the data segment of the binary.
    prompt: .ascii "\n> "
    prompt_len: .word 3
    buffer: .fill 100, 1, 0 // Reserve 100 bytes of memory to store user input.
    
.section .text
// .section .text contains the actual executable instructions.
.global _start

_start:
    // The entry point of the program.
main_loop:
    // 1. Display the prompt to the user.
    bl display_prompt
    
    // 2. Wait for the user to type something.
    bl read_input
    
    // syscalls usually return the result (or error) in r0.
    // For sys_read, r0 is the number of bytes actually read.
    cmp r0, #0
    ble main_loop        // If 0 or negative (error/EOF), start over.
    
    // 3. Attempt to process the command entered.
    bl execute_command
    
    // 4. Repeat the cycle.
    b main_loop

display_prompt:
    // We use the 'write' system call to output text to the terminal.
    // System calls are the interface between user programs and the OS kernel.
    
    mov r0, #1              // Argument 1: File descriptor. 1 = stdout (standard output).
    ldr r1, =prompt         // Argument 2: Pointer to the string to print.
    ldr r2, =prompt_len     // Load the address where prompt_len is stored.
    ldr r2, [r2]            // Dereference: get the actual value (3) from that address.
    
    mov r7, #4              // Syscall number: 4 is sys_write in ARM EABI.
                            // r7 is the standard register for syscall numbers on ARM 32-bit.
    swi 0                   // 'Software Interrupt' triggers the kernel to perform the syscall.
    bx lr                   // Return to the caller.

read_input:
    // We use the 'read' system call to get input from the keyboard.
    
    mov r0, #0              // Argument 1: File descriptor. 0 = stdin (standard input).
    ldr r1, =buffer         // Argument 2: Memory address where the input should be stored.
    mov r2, #100            // Argument 3: Maximum number of bytes to read.
    
    mov r7, #3              // Syscall number: 3 is sys_read in ARM EABI.
    swi 0                   // Trigger the kernel.
    bx lr                   // Return to the caller.

execute_command:
    // This is where a real shell would parse the input and call execve().
    // For now, we demonstrate the 'fork' mechanism.
    // fork() creates a nearly identical copy of the current process.
    
    mov r7, #291            // Syscall number: 291 is sys_fork.
    swi 0                   
    
    // After the fork syscall:
    // - The parent process receives the PID of the child in r0.
    // - The child process receives 0 in r0.
    // This is how the program knows if it is the parent or the child.
    
    cmp r0, #0
    beq child_process       // If r0 == 0, we are in the child process.
    b   parent_process      // Otherwise, we are in the parent process.

child_process:
    // The child process usually replaces itself with a new program (execve).
    // Here, it just exits to keep the example simple.
    mov r7, #1              // Syscall number: 1 is sys_exit.
    mov r0, #0              // Exit code: 0 means success.
    swi 0

parent_process:
    // The parent typically waits for the child to finish before continuing.
    // This prevents 'zombie processes' from cluttering the system.
    
    mov r7, #129            // Syscall number: 129 is sys_wait.
    swi 0
    
    // Return to the main loop to show the prompt again.
    b main_loop
