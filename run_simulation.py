
import re
import shutil
import subprocess
from pathlib import Path

from generate_program import generate_program


# Project paths
PROJECT_DIR = Path(__file__).resolve().parent
RTL_DIR = PROJECT_DIR / "rtl"
TB_FILE = PROJECT_DIR / "tb" / "riscv_cpu_tb.sv"

SIM_FILE = PROJECT_DIR / "cpu_rtl_sim.vvp"

# Icarus Verilog installation paths
IVERILOG_PATH = Path(r"C:\msys64\ucrt64\bin\iverilog.exe")
VVP_PATH = Path(r"C:\msys64\ucrt64\bin\vvp.exe")

# RISC-V operation codes used by the testbench
OP_CODES = {
    "ADD": 0,
    "MUL": 1,
    "DIV": 2,
    "REM": 3
}


def find_tool(path, tool_name):
    if path.exists():
        return str(path)

    found = shutil.which(tool_name)

    if found:
        return found

    raise FileNotFoundError(
        f"{tool_name} was not found. Check your Icarus Verilog installation."
    )


def read_number(pattern, output):
    match = re.search(pattern, output, re.IGNORECASE)

    if match:
        return int(match.group(1))

    return None


def run_cpu_simulation(x1, x2, operation="ADD"):

    result = {
        "status": "ERROR",
        "operation": str(operation).upper(),
        "error": None,
        "x1": None,
        "x2": None,
        "x3": None,
        "memory0": None,
        "instructions": 4,
        "total_instructions": None,
        "total_cycles": None,
        "cpi": None,
        "trace": [],
        "registers": [],
        "raw_output": ""
    }

    try:
        # Validate inputs
        x1 = int(x1)
        x2 = int(x2)
        operation = str(operation).upper()

        if operation not in OP_CODES:
            raise ValueError("Invalid operation")

        if not -2048 <= x1 <= 2047:
            raise ValueError("x1 must be between -2048 and 2047")

        if not -2048 <= x2 <= 2047:
            raise ValueError("x2 must be between -2048 and 2047")

        if operation in ["DIV", "REM"] and x2 == 0:
            raise ValueError("Division by zero is not allowed")

        result["operation"] = operation

        # Generate machine instructions
        generate_program(x1, x2, operation)

        hex_file = PROJECT_DIR / "dashboard_program.hex"

        if not hex_file.exists():
            raise FileNotFoundError("dashboard_program.hex was not created")

        # Find Icarus Verilog executables
        iverilog = find_tool(IVERILOG_PATH, "iverilog")
        vvp = find_tool(VVP_PATH, "vvp")

        # Collect RTL source files
        rtl_files = sorted(RTL_DIR.glob("*.sv"))

        if not rtl_files:
            raise FileNotFoundError("No SystemVerilog files found in rtl folder")

        if not TB_FILE.exists():
            raise FileNotFoundError("riscv_cpu_tb.sv was not found")

        # Compile the RTL CPU and testbench
        compile_command = [
            iverilog,
            "-g2012",
            "-s", "riscv_cpu_tb",
            "-o", str(SIM_FILE),
            *[str(file) for file in rtl_files],
            str(TB_FILE)
        ]

        compile_process = subprocess.run(
            compile_command,
            cwd=str(PROJECT_DIR),
            capture_output=True,
            text=True,
            timeout=60
        )

        if compile_process.returncode != 0:
            raise RuntimeError(
                "RTL compilation failed:\n" +
                compile_process.stderr
            )

        # Run the actual RTL simulation
        simulation_command = [
            vvp,
            str(SIM_FILE),
            f"+X1={x1}",
            f"+X2={x2}",
            f"+OP={OP_CODES[operation]}",
            "+INSTRUCTIONS=4"
        ]

        simulation_process = subprocess.run(
            simulation_command,
            cwd=str(PROJECT_DIR),
            capture_output=True,
            text=True,
            timeout=60
        )

        output = (
            simulation_process.stdout +
            "\n" +
            simulation_process.stderr
        )

        result["raw_output"] = output

        if simulation_process.returncode != 0:
            raise RuntimeError("RTL simulation failed:\n" + output)

        if "CPU TEST PASSED" not in output:
            raise RuntimeError(
                "CPU test did not report PASS. Check simulation output:\n" +
                output
            )

        # Read register and memory results
        result["x1"] = read_number(
            r"Register\s+x1\s*=\s*(-?\d+)", output
        )

        result["x2"] = read_number(
            r"Register\s+x2\s*=\s*(-?\d+)", output
        )

        result["x3"] = read_number(
            r"Register\s+x3\s*=\s*(-?\d+)", output
        )

        result["memory0"] = read_number(
            r"Memory\[0\]\s*=\s*(-?\d+)", output
        )

        # Read performance information
        result["total_cycles"] = read_number(
            r"TOTAL_CYCLES\s*=\s*(\d+)", output
        )

        result["total_instructions"] = read_number(
            r"TOTAL_INSTRUCTIONS\s*=\s*(\d+)", output
        )

        cpi_match = re.search(
            r"CPI\s*=\s*([0-9.]+)", output, re.IGNORECASE
        )

        if cpi_match:
            result["cpi"] = float(cpi_match.group(1))

        if result["x3"] is None or result["memory0"] is None:
            raise RuntimeError(
                "Could not read CPU register or memory results:\n" + output
            )

        # Extract execution trace
        result["trace"] = [
            line.strip()
            for line in output.splitlines()
            if "TRACE" in line.upper()
        ]

        # Extract register values if printed by the testbench
        register_matches = re.findall(
            r"Register\s+(x\d+)\s*=\s*(-?\d+)",
            output,
            re.IGNORECASE
        )

        result["registers"] = [
            {
                "register": register.lower(),
                "value": int(value)
            }
            for register, value in register_matches
        ]

        # Successful RTL simulation
        result["status"] = "PASS"
        result["x1"] = x1
        result["x2"] = x2
        result["error"] = None

        return result

    except Exception as error:
        result["status"] = "ERROR"
        result["error"] = str(error)
        return result
