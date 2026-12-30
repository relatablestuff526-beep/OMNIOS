import Foundation

/// Safe, zero-crash scientific expression evaluator (tokenizer + shunting-yard + RPN stack).
/// Supports: +, -, *, /, ^, %, parentheses, unary minus, constants (pi, e), functions
/// (sin, cos, tan, asin, acos, atan, sqrt, abs, ln, log, exp, floor, ceil), and optional variable x.
public enum ExpressionEvaluator {
    public enum EvalError: LocalizedError {
        case invalidCharacter(Character)
        case mismatchedParentheses
        case unknownIdentifier(String)
        case malformedExpression

        public var errorDescription: String? {
            switch self {
            case .invalidCharacter(let ch): "Invalid character '\(ch)'."
            case .mismatchedParentheses: "Mismatched parentheses."
            case .unknownIdentifier(let id): "Unknown identifier '\(id)'."
            case .malformedExpression: "Malformed mathematical expression."
            }
        }
    }

    private enum Token {
        case number(Double)
        case variable
        case op(String)
        case function(String)
        case lparen
        case rparen
    }

    private static let functions: Set<String> = [
        "sin", "cos", "tan", "asin", "acos", "atan",
        "sqrt", "abs", "ln", "log", "exp", "floor", "ceil", "sinh", "cosh", "tanh"
    ]

    public static func evaluate(_ expression: String, x: Double = 0, degrees: Bool = false) throws -> Double {
        let tokens = try tokenize(expression)
        let rpn = try toRPN(tokens)
        return try evalRPN(rpn, x: x, degrees: degrees)
    }

    private static func tokenize(_ raw: String) throws -> [Token] {
        var tokens: [Token] = []
        let chars = Array(raw.replacingOccurrences(of: "×", with: "*")
            .replacingOccurrences(of: "÷", with: "/")
            .replacingOccurrences(of: "−", with: "-")
            .replacingOccurrences(of: "π", with: "pi"))
        var i = 0
        var expectUnary = true

        while i < chars.count {
            let c = chars[i]
            if c.isWhitespace {
                i += 1
                continue
            }
            if c.isNumber || c == "." {
                var s = ""
                while i < chars.count && (chars[i].isNumber || chars[i] == ".") {
                    s.append(chars[i])
                    i += 1
                }
                guard let val = Double(s) else { throw EvalError.malformedExpression }
                tokens.append(.number(val))
                expectUnary = false
                continue
            }
            if c.isLetter {
                var id = ""
                while i < chars.count && (chars[i].isLetter || chars[i].isNumber) {
                    id.append(chars[i])
                    i += 1
                }
                let lower = id.lowercased()
                if lower == "pi" {
                    tokens.append(.number(Double.pi))
                    expectUnary = false
                } else if lower == "e" {
                    tokens.append(.number(exp(1.0)))
                    expectUnary = false
                } else if lower == "x" {
                    tokens.append(.variable)
                    expectUnary = false
                } else if functions.contains(lower) {
                    tokens.append(.function(lower))
                    expectUnary = true
                } else {
                    throw EvalError.unknownIdentifier(id)
                }
                continue
            }
            if c == "(" {
                tokens.append(.lparen)
                expectUnary = true
                i += 1
            } else if c == ")" {
                tokens.append(.rparen)
                expectUnary = false
                i += 1
            } else if c == "-" && expectUnary {
                tokens.append(.op("u-"))
                expectUnary = true
                i += 1
            } else if "+-*/^%".contains(c) {
                tokens.append(.op(String(c)))
                expectUnary = true
                i += 1
            } else {
                throw EvalError.invalidCharacter(c)
            }
        }
        return tokens
    }

    private static func precedence(_ op: String) -> Int {
        switch op {
        case "+", "-": 1
        case "*", "/", "%": 2
        case "u-": 3
        case "^": 4
        default: 0
        }
    }

    private static func isRightAssociative(_ op: String) -> Bool {
        op == "^" || op == "u-"
    }

    private static func toRPN(_ tokens: [Token]) throws -> [Token] {
        var output: [Token] = []
        var stack: [Token] = []

        for tok in tokens {
            switch tok {
            case .number, .variable:
                output.append(tok)
            case .function:
                stack.append(tok)
            case .op(let o1):
                while let top = stack.last {
                    if case .op(let o2) = top {
                        let cond = isRightAssociative(o1) ? (precedence(o1) < precedence(o2)) : (precedence(o1) <= precedence(o2))
                        if cond {
                            output.append(stack.removeLast())
                            continue
                        }
                    } else if case .function = top {
                        output.append(stack.removeLast())
                        continue
                    }
                    break
                }
                stack.append(tok)
            case .lparen:
                stack.append(tok)
            case .rparen:
                var found = false
                while let top = stack.popLast() {
                    if case .lparen = top {
                        found = true
                        break
                    }
                    output.append(top)
                }
                guard found else { throw EvalError.mismatchedParentheses }
                if let top = stack.last, case .function = top {
                    output.append(stack.removeLast())
                }
            }
        }

        while let top = stack.popLast() {
            if case .lparen = top { throw EvalError.mismatchedParentheses }
            output.append(top)
        }
        return output
    }

    private static func evalRPN(_ rpn: [Token], x: Double, degrees: Bool) throws -> Double {
        var stack: [Double] = []
        let trigFactor = degrees ? Double.pi / 180.0 : 1.0
        let invTrigFactor = degrees ? 180.0 / Double.pi : 1.0

        for tok in rpn {
            switch tok {
            case .number(let v):
                stack.append(v)
            case .variable:
                stack.append(x)
            case .op(let o):
                if o == "u-" {
                    guard let a = stack.popLast() else { throw EvalError.malformedExpression }
                    stack.append(-a)
                } else {
                    guard let b = stack.popLast(), let a = stack.popLast() else { throw EvalError.malformedExpression }
                    switch o {
                    case "+": stack.append(a + b)
                    case "-": stack.append(a - b)
                    case "*": stack.append(a * b)
                    case "/": stack.append(b == 0 ? .nan : a / b)
                    case "%": stack.append(a.truncatingRemainder(dividingBy: b))
                    case "^": stack.append(pow(a, b))
                    default: throw EvalError.malformedExpression
                    }
                }
            case .function(let fn):
                guard let a = stack.popLast() else { throw EvalError.malformedExpression }
                switch fn {
                case "sin": stack.append(sin(a * trigFactor))
                case "cos": stack.append(cos(a * trigFactor))
                case "tan": stack.append(tan(a * trigFactor))
                case "asin": stack.append(asin(a) * invTrigFactor)
                case "acos": stack.append(acos(a) * invTrigFactor)
                case "atan": stack.append(atan(a) * invTrigFactor)
                case "sinh": stack.append(sinh(a))
                case "cosh": stack.append(cosh(a))
                case "tanh": stack.append(tanh(a))
                case "sqrt": stack.append(sqrt(a))
                case "abs": stack.append(abs(a))
                case "ln": stack.append(log(a))
                case "log": stack.append(log10(a))
                case "exp": stack.append(exp(a))
                case "floor": stack.append(floor(a))
                case "ceil": stack.append(ceil(a))
                default: throw EvalError.unknownIdentifier(fn)
                }
            default:
                throw EvalError.malformedExpression
            }
        }
        guard stack.count == 1 else { throw EvalError.malformedExpression }
        return stack[0]
    }
}
