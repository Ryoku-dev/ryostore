.pragma library

// Hasler and Suesstrunk's colourfulness of RGBA pixels, as the maker's library measures a wallpaper.
function variant(data) {
    const count = data.length / 4;
    let rg = 0, yb = 0, rg2 = 0, yb2 = 0;
    for (let i = 0; i < data.length; i += 4) {
        const x = data[i] - data[i + 1], y = (data[i] + data[i + 1]) / 2 - data[i + 2];
        rg += x;
        yb += y;
        rg2 += x * x;
        yb2 += y * y;
    }
    const mx = rg / count, my = yb / count;
    const found = Math.sqrt(Math.max(0, rg2 / count - mx * mx) + Math.max(0, yb2 / count - my * my)) + 0.3 * Math.hypot(mx, my);
    return found < 10 ? "neutral" : found < 20 ? "content" : "tonal-spot";
}
