def make_addi(rd, rs1, immediate):
    imm = immediate & 0xFFF
    return (imm << 20) | (rs1 << 15) | (rd << 7) | 0x13


def make_r_type(rd, rs1, rs2, funct3, funct7):
    return (
        (funct7 << 25)
        | (rs2 << 20)
        | (rs1 << 15)
        | (funct3 << 12)
        | (rd << 7)
        | 0x33
    )


def make_sw(rs2, rs1, immediate=0):
    imm = immediate & 0xFFF
    return (
        (((imm >> 5) & 0x7F) << 25)
        | (rs2 << 20)
        | (rs1 << 15)
        | (0b010 << 12)
        | ((imm & 0x1F) << 7)
        | 0x23
    )


def generate_program(x1, x2, operation="ADD"):
    x1 = int(x1)
    x2 = int(x2)
    operation = operation.upper()

    if not -2048 <= x1 <= 2047:
        raise ValueError("x1 must be between -2048 and 2047")

    if not -2048 <= x2 <= 2047:
        raise ValueError("x2 must be between -2048 and 2047")

    operations = {
        "ADD": (0b000, 0b0000000),
        "MUL": (0b000, 0b0000001),
        "DIV": (0b100, 0b0000001),
        "REM": (0b110, 0b0000001)
    }

    if operation not in operations:
        raise ValueError("Invalid operation")

    funct3, funct7 = operations[operation]

    program = [
        make_addi(1, 0, x1),
        make_addi(2, 0, x2),
        make_r_type(3, 1, 2, funct3, funct7),
        make_sw(3, 0, 0)
    ]

    with open("dashboard_program.hex", "w") as file:
        for instruction in program:
            file.write(f"{instruction:08X}\n")

    return program
