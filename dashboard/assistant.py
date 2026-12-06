
def get_ai_response(question, cpu_data):
    """Local RISC-V engineering assistant. No API key required."""

    question = question.lower().strip()

    if not question:
        return "Please enter a question."

    if not cpu_data:
        return "Please run the CPU simulation first."

    status = cpu_data.get("status", "UNKNOWN")
    x1 = cpu_data.get("x1")
    x2 = cpu_data.get("x2")
    x3 = cpu_data.get("x3")
    memory0 = cpu_data.get("memory0")
    output = cpu_data.get("raw_output", "")

    if "warning" in question or "readmemh" in question:
        if "Not enough words" in output:
            return (
                "INSTRUCTION MEMORY WARNING\n\n"
                "Your program.hex file contains fewer instructions "
                "than the 256-word instruction memory can hold.\n\n"
                "This warning does not necessarily indicate failure. "
                "Your current CPU test passed.\n\n"
                "You can initialize unused memory locations or adjust "
                "the instruction memory loading method."
            )
        return "No instruction-memory warning was detected in the captured output."

    if "x1" in question:
        return (
            "REGISTER x1 ANALYSIS\n\n"
            f"Current value: {x1}\n\n"
            "Instruction 00500093 loads the immediate value 5 "
            "into register x1."
        )

    if "x2" in question:
        return (
            "REGISTER x2 ANALYSIS\n\n"
            f"Current value: {x2}\n\n"
            "Instruction 00A00113 loads the immediate value 10 "
            "into register x2."
        )

    if any(word in question for word in ["x3", "addition", "add", "alu"]):
        expected = (
            x1 + x2
            if isinstance(x1, int) and isinstance(x2, int)
            else "unknown"
        )

        return (
            "ALU / ADDITION ANALYSIS\n\n"
            f"x1 = {x1}\n"
            f"x2 = {x2}\n"
            f"x3 = {x3}\n\n"
            f"Expected result: {expected}\n\n"
            "The third instruction adds the values in x1 and x2. "
            "Here, 5 + 10 = 15. The observed x3 value should be 15."
        )

    if "memory" in question or "store" in question:
        return (
            "MEMORY ANALYSIS\n\n"
            f"Memory[0] = {memory0}\n\n"
            "The program stores the value from x3 at memory address 0. "
            "For this test, the expected value is 15."
        )

    if any(word in question for word in ["status", "result", "pass", "fail"]):
        return (
            "SIMULATION STATUS\n\n"
            f"Status: {status}\n"
            f"x1 = {x1}\n"
            f"x2 = {x2}\n"
            f"x3 = {x3}\n"
            f"Memory[0] = {memory0}\n\n"
            + (
                "The CPU testbench reported PASS."
                if status == "PASS"
                else "Check the simulation output for errors."
            )
        )

    if any(word in question for word in ["debug", "error", "bug"]):
        if status == "PASS":
            return (
                "DEBUGGING REPORT\n\n"
                "The latest CPU testbench passed.\n"
                "The observed register and memory values match "
                "the expected results for this test.\n\n"
                "This does not prove every instruction works. "
                "Test additional instructions and edge cases."
            )

        return (
            "DEBUGGING REPORT\n\n"
            "The CPU test did not report PASS. Check compilation "
            "errors, testbench assertions, and simulation output."
        )

    return (
        "LOCAL RISC-V ENGINEERING ASSISTANT\n\n"
        "I can analyze your current simulation using built-in rules.\n\n"
        "Try asking:\n"
        "- Why is x3 equal to 15?\n"
        "- Explain register x1\n"
        "- Explain the warning\n"
        "- What is stored in memory?\n"
        "- Show simulation status\n"
        "- Debug the CPU"
    )
