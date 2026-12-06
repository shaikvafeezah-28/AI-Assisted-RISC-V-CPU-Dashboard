# 🚀 AI-Assisted RISC-V CPU Dashboard

An educational RISC-V processor implementation combining **SystemVerilog RTL design, Python-based instruction generation, Icarus Verilog simulation, and an interactive Flask dashboard.**

## 📌 Project Overview

This project demonstrates the design and simulation of a simple RISC-V CPU using hardware description language and software tools.

Users can enter two input values, select an arithmetic operation, and execute the generated RISC-V instructions through the SystemVerilog CPU simulation.

The dashboard displays execution results, register values, memory output, instruction traces, and performance metrics.

## ✨ Key Features

- RISC-V CPU implementation using SystemVerilog.
- Python-based RISC-V machine-code instruction generator.
- RTL compilation and simulation using Icarus Verilog.
- Interactive web dashboard using Flask.
- Arithmetic operations: ADD, MUL, DIV and REM.
- Register file monitoring.
- Instruction execution trace.
- Data memory output.
- CPU performance metrics:
  - Total clock cycles
  - Total instructions
  - Cycles Per Instruction (CPI)
- AI assistant endpoint for CPU-related questions.

## 🏗️ System Architecture

```text
User Inputs
    |
    v
Python Instruction Generator
    |
    v
RISC-V Machine Code
    |
    v
Instruction Memory
    |
    v
Instruction Decoder
    |
    v
Control Unit
    |
    v
Register File
    |
    v
ALU / ALU Control
    |
    v
Data Memory
    |
    v
Execution Results
    |
    v
Flask Dashboard
```

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| SystemVerilog | CPU RTL design |
| Python | Instruction generation and simulation control |
| Icarus Verilog | RTL compilation and simulation |
| Flask | Web application |
| HTML | Dashboard structure |
| CSS | Dashboard styling |
| JavaScript | Dashboard interactions |
| Git & GitHub | Version control |

## 📂 Project Structure

```text
AI-Assisted-RISC-V-CPU-Dashboard/
│
├── rtl/
│   ├── alu32.sv
│   ├── alu_control.sv
│   ├── control_unit.sv
│   ├── data_memory.sv
│   ├── decoder.sv
│   ├── fifo.sv
│   ├── immgen.sv
│   ├── instruction_fields.sv
│   ├── instruction_memory.sv
│   ├── pc.sv
│   ├── regfile.sv
│   ├── riscv_cpu.sv
│   └── uart_tx.sv
│
├── tb/
│   ├── alu32_tb.sv
│   ├── alu_control_tb.sv
│   ├── control_unit_tb.sv
│   ├── data_memory_tb.sv
│   ├── decoder_tb.sv
│   ├── fifo_tb.sv
│   ├── immgen_tb.sv
│   ├── instruction_fields_tb.sv
│   ├── instruction_memory_tb.sv
│   ├── pc_tb.sv
│   ├── regfile_tb.sv
│   ├── riscv_cpu_tb.sv
│   └── uart_tx_tb.sv
│
├── dashboard/
│   ├── app.py
│   ├── assistant.py
│   ├── static/
│   │   └── style.css
│   └── templates/
│       └── index.html
│
├── generate_program.py
├── run_simulation.py
├── dashboard_program.hex
├── program_backup.hex
└── .gitignore
```

## ⚙️ Installation and Setup

### 1. Install Python

Install Python and verify:

```powershell
py --version
```

### 2. Install Flask

Open the VS Code terminal:

```powershell
py -m pip install flask
```

### 3. Install Icarus Verilog

Install Icarus Verilog using MSYS2 or another supported installation method.

For the MSYS2 UCRT64 installation used during development, add its executable directory to your PowerShell PATH:

```powershell
$env:Path = "C:\msys64\ucrt64\bin;" + $env:Path
```

Verify:

```powershell
iverilog -V
vvp -V
```

### 4. Run the Project

Open the project folder in VS Code.

Run:

```powershell
py dashboard/app.py
```

Open your browser:

```text
http://127.0.0.1:5000/
```

## 🧪 Supported Operations

| Operation | Description |
|---|---|
| ADD | Addition |
| MUL | Multiplication |
| DIV | Division |
| REM | Remainder |

Example test cases:

| Operation | Input 1 | Input 2 | Expected Result |
|---|---:|---:|---:|
| ADD | 5 | 10 | 15 |
| MUL | 5 | 10 | 50 |
| DIV | 22 | 5 | 4 |
| REM | 22 | 5 | 2 |

## 📊 Performance Metrics

The dashboard displays:

- Total clock cycles
- Total executed instructions
- Cycles Per Instruction (CPI)

CPI is calculated as:

```text
CPI = Total Clock Cycles / Total Instructions
```

For the tested four-instruction program, the simulation reported 12 cycles and a CPI of 3.00. This is a result of the current testbench execution, not a general processor benchmark.

## 🎯 Learning Outcomes

Through this project, I gained practical experience in:

- RISC-V processor architecture.
- RTL design using SystemVerilog.
- Arithmetic Logic Unit implementation.
- Instruction encoding and decoding.
- Register file and memory design.
- Hardware simulation and debugging.
- Python and hardware-software integration.
- Building interactive engineering dashboards.

## 🔮 Future Enhancements

- Expand RISC-V instruction support.
- Implement additional processor instructions.
- Improve pipeline architecture.
- Add waveform visualization.
- Explore FPGA synthesis and hardware implementation.
- Enhance AI-assisted debugging and explanations.

## 👩‍💻 Developer

**ECE 3rd-Year Student | Software ECE**

Interested in VLSI Design, RTL Design, Digital Systems and Semiconductor Technologies.

## 🔗 GitHub Repository

[AI-Assisted RISC-V CPU Dashboard](https://github.com/shaikvafeezah-28/AI-Assisted-RISC-V-CPU-Dashboard)

## 📸 Project Screenshots

### Main Dashboard
![Main Dashboard](screenshots/01-main-dashboard.webp)

### Results, Performance and Registers
![Results and Registers](screenshots/02-results-performance-registers.webp)

### Instruction Trace and Datapath
![Instruction Trace](screenshots/03-instruction-trace-datapath.webp)

### RTL Output and AI Assistant
![RTL Output and AI Assistant](screenshots/04-rtl-output-ai-assistant.webp)


