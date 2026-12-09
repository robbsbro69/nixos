#!/usr/bin/env python3
"""Safe arithmetic evaluator for the Quickshell launcher.

Only numeric literals, + - * / // % **, unary +/- and a small set of
math functions/constants are allowed. No names, attributes, subscripts,
comprehensions or imports -- so user input can never run code.
"""

import ast
import math
import sys

MAX_LEN = 256
MAX_NODES = 256
MAX_EXP = 1000


class SafeError(Exception):
    pass


def _pow(a, b):
    if isinstance(b, (int, float)) and abs(b) > MAX_EXP:
        raise SafeError("exponent too large")
    result = a**b
    if isinstance(result, (int, float)) and abs(result) > 1e100:
        raise SafeError("result too large")
    return result


def _factorial(n):
    if not isinstance(n, int) or isinstance(n, bool) or n < 0 or n > 1000:
        raise SafeError("factorial argument out of range")
    return math.factorial(n)


def _round(x, ndigits=None):
    if ndigits is None:
        return round(x)
    if not isinstance(ndigits, int) or abs(ndigits) > 15:
        raise SafeError("round precision out of range")
    return round(x, ndigits)


_BIN = {
    ast.Add: lambda a, b: a + b,
    ast.Sub: lambda a, b: a - b,
    ast.Mult: lambda a, b: a * b,
    ast.Div: lambda a, b: a / b,
    ast.FloorDiv: lambda a, b: a // b,
    ast.Mod: lambda a, b: a % b,
    ast.Pow: _pow,
}

_UN = {
    ast.UAdd: lambda a: +a,
    ast.USub: lambda a: -a,
}

_FUNCS = {
    "sqrt": math.sqrt,
    "sin": math.sin,
    "cos": math.cos,
    "tan": math.tan,
    "asin": math.asin,
    "acos": math.acos,
    "atan": math.atan,
    "log": math.log,
    "log10": math.log10,
    "log2": math.log2,
    "exp": math.exp,
    "abs": abs,
    "round": _round,
    "floor": math.floor,
    "ceil": math.ceil,
    "factorial": _factorial,
}

_CONSTS = {
    "pi": math.pi,
    "e": math.e,
    "tau": math.tau,
}


def _check(node, depth=0):
    if depth > 40:
        raise SafeError("expression too deep")
    if isinstance(node, ast.Expression):
        _check(node.body, depth + 1)
    elif isinstance(node, ast.Constant):
        if isinstance(node.value, bool) or not isinstance(node.value, (int, float)):
            raise SafeError("only numbers are allowed")
        if abs(node.value) > 1e100:
            raise SafeError("number too large")
    elif isinstance(node, ast.BinOp):
        if type(node.op) not in _BIN:
            raise SafeError("operator not allowed")
        _check(node.left, depth + 1)
        _check(node.right, depth + 1)
    elif isinstance(node, ast.UnaryOp):
        if type(node.op) not in _UN:
            raise SafeError("operator not allowed")
        _check(node.operand, depth + 1)
    elif isinstance(node, ast.Name):
        if node.id not in _CONSTS:
            raise SafeError("unknown name: " + node.id)
    elif isinstance(node, ast.Call):
        if not isinstance(node.func, ast.Name) or node.func.id not in _FUNCS:
            raise SafeError("function not allowed")
        if node.keywords:
            raise SafeError("keyword arguments not allowed")
        for arg in node.args:
            _check(arg, depth + 1)
    else:
        raise SafeError("unsupported expression")


def _eval(node):
    if isinstance(node, ast.Expression):
        return _eval(node.body)
    if isinstance(node, ast.Constant):
        return node.value
    if isinstance(node, ast.BinOp):
        return _BIN[type(node.op)](_eval(node.left), _eval(node.right))
    if isinstance(node, ast.UnaryOp):
        return _UN[type(node.op)](_eval(node.operand))
    if isinstance(node, ast.Name):
        return _CONSTS[node.id]
    if isinstance(node, ast.Call):
        return _FUNCS[node.func.id](*[_eval(a) for a in node.args])
    raise SafeError("unsupported expression")


def main(argv):
    expr = argv[1] if len(argv) > 1 else ""
    if not expr.strip():
        return 1
    if len(expr) > MAX_LEN:
        print("expression too long", file=sys.stderr)
        return 1
    try:
        tree = ast.parse(expr, mode="eval")
    except SyntaxError:
        print("invalid expression", file=sys.stderr)
        return 1
    try:
        _check(tree)
        if sum(1 for _ in ast.walk(tree)) > MAX_NODES:
            raise SafeError("expression too complex")
        value = _eval(tree)
    except (SafeError, ZeroDivisionError, ValueError, OverflowError, TypeError) as exc:
        print(str(exc) or "invalid expression", file=sys.stderr)
        return 1

    if isinstance(value, complex):
        print("complex result not supported", file=sys.stderr)
        return 1
    if isinstance(value, float):
        if math.isnan(value) or math.isinf(value):
            print("undefined", file=sys.stderr)
            return 1
        if value.is_integer() and abs(value) < 1e15:
            print(int(value))
        else:
            print(f"{value:.12g}")
    else:
        print(value)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
