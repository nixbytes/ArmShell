# ArmShell 🐚

[![Architecture: ARM 32-bit](https://img.shields.io/badge/Architecture-ARM%2032--bit-blue.svg)](#)
[![Language: Assembly](https://img.shields.io/badge/Language-ARM%20Assembly-green.svg)](#)
[![Platform: Linux](https://img.shields.io/badge/Platform-Linux-lightgrey.svg)](#)

**ArmShell** is a minimalist, educational command-line interpreter implemented entirely in 32-bit ARM Assembly. This project is designed as a learning tool for developers who want to understand how shells interact with the Linux kernel at the lowest possible level.

## 🎯 Project Objective
The goal of this project is to demystify the "Process Lifecycle" of a Unix shell:
1.  **Prompting:** Printing to the screen via `sys_write`.
2.  **Input Capture:** Reading keyboard input into memory buffers via `sys_read`.
3.  **Process Orchestration:** Creating new processes via `sys_fork` and managing them with `sys_wait`.

## 🎓 Learning Guide: How it Works
For those new to Assembly or OS internals, here is the core logic used in this shell:

### 1. System Calls (Syscalls)
A program cannot talk to the hardware directly. Instead, it asks the Linux Kernel to do it. This is called a **System Call**. 
- In ARM 32-bit, we put the **syscall number** in register `r7`.
- We then trigger the kernel using the `swi 0` (Software Interrupt) instruction.
- The kernel reads `r7`, performs the task, and returns the result in `r0`.

### 2. The Fork-Wait Pattern
When you run a command in a shell, the shell doesn't "become" that command. Instead:
- **Fork:** The shell calls `sys_fork`, which clones the current process. Now there are two identical processes (Parent and Child).
- **Differentiate:** The kernel returns `0` to the Child and the Child's PID to the Parent. This allows the code to branch: `if (r0 == 0) { /* I am the child */ }`.
- **Wait:** The Parent calls `sys_wait` to stay paused until the child finishes, ensuring the terminal doesn't print the next prompt while the child is still working.

## 🛠 Technical Architecture
ArmShell operates on the **ARM EABI (Embedded Application Binary Interface)**.

### The Execution Loop
| Stage | Logic | System Call | Register Usage (32-bit) |
| :--- | :--- | :--- | :--- |
| **1. Display** | Print the `>` prompt. | `sys_write` (4) | `r0=1`, `r1=&buf`, `r2=len`, `r7=4` |
| **2. Read** | Capture user string. | `sys_read` (3) | `r0=0`, `r1=&buf`, `r2=max_len`, `r7=3` |
| **3. Fork** | Clone the current process. | `sys_fork` (291) | `r7=291` |
| **4. Wait** | Parent waits for child. | `sys_wait` (129) | `r7=129` |

## 🚀 Getting Started

### Prerequisites
To build and run this on an x86_64 machine (via emulation), you will need:

**On macOS (via Homebrew):**
```bash
brew install qemu arm-none-eabi-gcc
```

**On Linux:**
```bash
sudo apt-get install qemu-user binutils-arm-linux-gnueabi
```

> [!IMPORTANT]
> Ensure you are using **QEMU User-Mode** (`qemu-arm`). The **System Emulator** (`qemu-system-arm`) is for booting full operating systems and cannot run a single binary directly.


### Quick Start (Recommended)
Use the provided automation script to handle assembling, linking, and launching in QEMU:
```bash
chmod +x run_shell.sh
./run_shell.sh
```

### Manual Build
If you prefer to build manually:
```bash
# 1. Assemble
arm-linux-gnueabi-as -o armshell.o asmsh.s

# 2. Link
arm-linux-gnueabi-ld -o armshell armshell.o

# 3. Run
qemu-arm ./armshell
```

## 🎨 Customization: Adding Colors
You can change the color of the prompt by adding ANSI escape codes to the `.data` section of `asmsh.s`.

**Example for a Green Prompt:**
1. Change the prompt string:
   `prompt: .ascii "\033[32m\n> \033[0m"`
2. Update the length to match the new byte count:
   `prompt_len: .word 12`

*Common Codes:*
- Green: `\033[32m`
- Red: `\033[31m`
- Reset: `\033[0m`

## 🗺 Roadmap
- [ ] **Argument Parsing:** Implementing a parser to split input strings into an `argv` array.
- [ ] **Program Execution:** Implementing `sys_execve` to run actual binaries (e.g., `/bin/ls`).
- [ ] **Built-in Commands:** Adding `cd` and `exit` functionality.
- [ ] **Redirection:** Implementing `sys_dup2` for pipe (`|`) and redirection (`>`) support.

## 📜 License
This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
