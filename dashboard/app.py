
from flask import Flask, render_template, request
from pathlib import Path
import sys

PROJECT_DIR = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(PROJECT_DIR))

from run_simulation import run_cpu_simulation
from assistant import get_ai_response

app = Flask(__name__)

OPERATIONS = ["ADD", "MUL", "DIV", "REM"]


def error_result(operation, message):
    return {
        "status": "ERROR",
        "operation": operation,
        "error": message,
        "x1": None,
        "x2": None,
        "x3": None,
        "memory0": None,
        "instructions": 0,
        "total_instructions": None,
        "total_cycles": None,
        "cpi": None,
        "trace": [],
        "registers": [],
        "raw_output": ""
    }


@app.route("/", methods=["GET", "POST"])
def index():

    x1 = 5
    x2 = 10
    operation = "ADD"
    result = None

    if request.method == "POST":
        try:
            x1 = int(request.form.get("x1", 5))
            x2 = int(request.form.get("x2", 10))
            operation = request.form.get(
                "operation", "ADD"
            ).upper()

            if not -2048 <= x1 <= 2047:
                raise ValueError(
                    "x1 must be between -2048 and 2047."
                )

            if not -2048 <= x2 <= 2047:
                raise ValueError(
                    "x2 must be between -2048 and 2047."
                )

            if operation not in OPERATIONS:
                raise ValueError(
                    "Select ADD, MUL, DIV or REM."
                )

            if operation in ["DIV", "REM"] and x2 == 0:
                raise ValueError(
                    "Division by zero is not allowed."
                )

            # Run actual SystemVerilog RTL simulation
            result = run_cpu_simulation(
                x1, x2, operation
            )

        except (ValueError, TypeError) as error:
            result = error_result(operation, str(error))

        except Exception as error:
            app.logger.exception("CPU simulation error")
            result = error_result(
                operation,
                "Unexpected error: " + str(error)
            )

    return render_template(
        "index.html",
        x1=x1,
        x2=x2,
        operation=operation,
        operations=OPERATIONS,
        result=result,
        output=result.get("raw_output", "") if result else ""
    )


@app.route("/ask", methods=["POST"])
def ask():

    question = request.form.get(
        "question", ""
    ).strip()

    if not question:
        return "Please enter a question.", 400

    cpu_data = {
        "project": "AI-Assisted RISC-V CPU Dashboard",
        "architecture": "RV32",
        "registers": 32,
        "inputs": ["x1", "x2"],
        "output": ["x3", "Memory[0]"],
        "operations": OPERATIONS,
        "components": [
            "Program Counter",
            "Instruction Memory",
            "Instruction Decoder",
            "Register File",
            "ALU",
            "ALU Control",
            "Data Memory",
            "Control Unit"
        ],
        "simulation": (
            "SystemVerilog RTL simulation "
            "using Icarus Verilog"
        ),
        "instruction_generation": (
            "Python RISC-V machine-code generator"
        ),
        "testbench": "SystemVerilog testbench",
        "performance_metrics": [
            "Total cycles",
            "Total instructions",
            "Cycles per instruction (CPI)"
        ]
    }

    try:
        answer = get_ai_response(question, cpu_data)
        return str(answer)

    except Exception as error:
        app.logger.exception("AI assistant error")
        return f"Assistant error: {error}", 500


if __name__ == "__main__":
    app.run(
        host="127.0.0.1",
        port=5000,
        debug=True
    )
