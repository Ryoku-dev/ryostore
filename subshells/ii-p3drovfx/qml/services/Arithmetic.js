// Small arithmetic stays instant. Leave functions, conversions and incomplete
// expressions to the launcher's existing calculator process.
function calculate(input) {
    if (!input || input.length > 512 || !/[+*/%-]/.test(input))
        return null;
    const tokens = input.match(/(?:\d+\.?\d*|\.\d+)|\*\*|\S/g) || [];
    let index = 0;

    function expression(minimum, depth) {
        if (depth > 32)
            return NaN;
        const first = tokens[index++];
        let left;
        if (first === "(") {
            left = expression(0, depth + 1);
            if (tokens[index++] !== ")")
                return NaN;
        } else if (first === "+" || first === "-") {
            left = expression(3, depth + 1) * (first === "-" ? -1 : 1);
        } else {
            left = Number(first);
        }
        while (Number.isFinite(left)) {
            const op = tokens[index];
            const rank = op === "+" || op === "-" ? 1
                : op === "*" || op === "/" || op === "%" ? 2
                : op === "**" ? 3 : 0;
            if (!rank || rank < minimum)
                break;
            index++;
            const right = expression(op === "**" ? rank : rank + 1, depth + 1);
            if (!Number.isFinite(right))
                return NaN;
            switch (op) {
            case "+": left += right; break;
            case "-": left -= right; break;
            case "*": left *= right; break;
            case "/": left /= right; break;
            case "%": left %= right; break;
            case "**": left = Math.pow(left, right); break;
            }
        }
        return left;
    }

    const result = expression(0, 0);
    return index === tokens.length && Number.isFinite(result) ? String(result) : null;
}

if (typeof module !== "undefined" && module && module.exports)
    module.exports = { calculate };
