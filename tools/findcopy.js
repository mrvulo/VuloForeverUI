#!/usr/bin/env node
// tools/findcopy.js -- does another addon carry our code?
//
//   node tools/findcopy.js <addon folder | .zip>  [--all]
//
// Every Lua file of the other addon is compared with every Lua file of ours:
//   exact   runs of 12 tokens as written (comments and spacing ignored)
//   shape   runs of 16 tokens with every plain name and string replaced by a
//           placeholder, so renamed locals and reworded strings still match;
//           names after "." or ":" (fields, methods, the game's API) and
//           numbers stay, because a copy keeps those and they are what makes
//           code distinctive
//   notes   our comment lines of 40+ characters found there word for word
// Libraries are skipped on both sides: they are shared by everyone.
// Read-only; a zip is unpacked into a temporary folder and removed again.
"use strict";
const fs = require("fs");
const os = require("os");
const path = require("path");
const { execFileSync } = require("child_process");

const ROOT = path.resolve(__dirname, "..");
const K = 12, KS = 16;
const LIB = /(^|[\\/])(libs?|libraries|embeds)([\\/]|$)|(^|[\\/])(LibStub|CallbackHandler|Ace\w*|LibSharedMedia|LibDataBroker|LibDeflate|LibDBIcon)/i;
const SKIP_DIRS = new Set([".git", "node_modules", "tools", "docs", ".claude", ".github"]);

function luaFiles(dir) {
    const out = [];
    (function walk(d) {
        for (const e of fs.readdirSync(d, { withFileTypes: true })) {
            const p = path.join(d, e.name);
            if (e.isDirectory()) { if (!SKIP_DIRS.has(e.name)) walk(p); }
            else if (e.name.toLowerCase().endsWith(".lua")) {
                const rel = path.relative(dir, p);
                if (!LIB.test(rel)) out.push({ rel, abs: p });
            }
        }
    })(dir);
    return out;
}

// Lua tokens: [type, text]; comments come back separately.
function tokenize(src) {
    const toks = [], notes = [];
    let i = 0;
    const n = src.length;
    const longEnd = (at) => {           // at points to the first '['
        const m = /^\[(=*)\[/.exec(src.slice(at, at + 64));
        if (!m) return -1;
        const close = "]" + m[1] + "]";
        const end = src.indexOf(close, at + m[0].length);
        return end < 0 ? n : end + close.length;
    };
    while (i < n) {
        const c = src[i];
        if (/\s/.test(c)) { i++; continue; }
        if (c === "-" && src[i + 1] === "-") {
            let end, body;
            if (src[i + 2] === "[" && (end = longEnd(i + 2)) > 0) {
                body = src.slice(i + 2, end);
            } else {
                end = src.indexOf("\n", i);
                if (end < 0) end = n;
                body = src.slice(i + 2, end);
            }
            for (const line of body.split("\n")) {
                const t = line.replace(/^[\s\-\[\]=]+|[\s\-\[\]=]+$/g, "").replace(/\s+/g, " ");
                if (t.length >= 40) notes.push(t);
            }
            i = end;
            continue;
        }
        if (c === "[" && /^\[=*\[/.test(src.slice(i, i + 64))) {
            const end = longEnd(i);
            toks.push(["S", src.slice(i, end)]);
            i = end;
            continue;
        }
        if (c === '"' || c === "'") {
            let j = i + 1;
            while (j < n && src[j] !== c && src[j] !== "\n") j += src[j] === "\\" ? 2 : 1;
            toks.push(["S", src.slice(i, j + 1)]);
            i = j + 1;
            continue;
        }
        let m = /^(0[xX][0-9a-fA-F.]+(?:[pP][+-]?\d+)?|\d*\.?\d+(?:[eE][+-]?\d+)?)/.exec(src.slice(i, i + 40));
        if (m && /[\d.]/.test(c)) { toks.push(["N", m[0]]); i += m[0].length; continue; }
        m = /^[A-Za-z_][A-Za-z0-9_]*/.exec(src.slice(i, i + 200));
        if (m) {
            const KW = /^(and|break|do|else|elseif|end|false|for|function|goto|if|in|local|nil|not|or|repeat|return|then|true|until|while)$/;
            toks.push([KW.test(m[0]) ? "K" : "I", m[0]]);
            i += m[0].length;
            continue;
        }
        m = /^(\.\.\.|\.\.|==|~=|<=|>=|::|<<|>>|\/\/|.)/.exec(src.slice(i, i + 3));
        toks.push(["O", m[0]]);
        i += m[0].length;
    }
    return { toks, notes };
}

// FNV-1a over a joined run, as a 32-bit number.
function hash(s) {
    let h = 0x811c9dc5;
    for (let i = 0; i < s.length; i++) { h ^= s.charCodeAt(i); h = Math.imul(h, 0x01000193) >>> 0; }
    return h;
}

function shingles(toks, shape) {
    const words = toks.map(([t, x], i) => {
        if (!shape || t !== "I" && t !== "S") return x;
        const prev = i > 0 ? toks[i - 1][1] : "";
        return t === "I" && (prev === "." || prev === ":") ? x : t;
    });
    const k = shape ? KS : K;
    const set = new Set();
    for (let i = 0; i + k <= words.length; i++) {
        const run = words.slice(i, i + k);
        // A run of few different words is a list (a locale table, a row of
        // numbers): every addon has those, they prove nothing.
        if (shape && new Set(run).size < 8) continue;
        set.add(hash(run.join("\u0001")));
    }
    return set;
}

function load(dir) {
    return luaFiles(dir).map((f) => {
        const { toks, notes } = tokenize(fs.readFileSync(f.abs, "latin1"));
        return { ...f, size: toks.length, exact: shingles(toks, false), shape: shingles(toks, true), notes };
    });
}

function overlap(a, b) {
    if (a.size === 0) return 0;
    let hit = 0;
    for (const h of a) if (b.has(h)) hit++;
    return hit / a.size;
}

function main() {
    const args = process.argv.slice(2);
    const all = args.includes("--all");
    const target = args.find((a) => !a.startsWith("--"));
    if (!target) {
        console.log("usage: node tools/findcopy.js <addon folder | .zip> [--all]");
        process.exit(2);
    }
    let dir = path.resolve(target), tmp;
    if (dir.toLowerCase().endsWith(".zip")) {
        tmp = fs.mkdtempSync(path.join(os.tmpdir(), "findcopy-"));
        execFileSync("unzip", ["-q", dir, "-d", tmp]);
        dir = tmp;
    }
    try {
        const ours = load(ROOT);
        const theirs = load(dir).filter((f) => f.size >= K);
        const allExact = new Set(), allShape = new Set(), ourNotes = new Set();
        for (const f of ours) {
            f.exact.forEach((h) => allExact.add(h));
            f.shape.forEach((h) => allShape.add(h));
            f.notes.forEach((t) => ourNotes.add(t));
        }

        let nExact = 0, nShape = 0, sumExact = 0, sumShape = 0, noteHits = 0;
        const rows = [];
        for (const t of theirs) {
            const exact = overlap(t.exact, allExact), shape = overlap(t.shape, allShape);
            nExact += t.exact.size;
            nShape += t.shape.size;
            sumExact += exact * t.exact.size;
            sumShape += shape * t.shape.size;
            const notes = t.notes.filter((x) => ourNotes.has(x)).length;
            noteHits += notes;
            // The verdict goes by single files: the union of all of ours knows
            // too many common shapes to prove anything by itself.
            let best = null, bestScore = 0;
            // Fewer runs than that (a locale table, a stub) say nothing either.
            if (shape >= 0.1 && t.shape.size >= 20) {
                for (const o of ours) {
                    const s = overlap(t.shape, o.shape);
                    if (s > bestScore) { bestScore = s; best = o.rel; }
                }
            }
            rows.push({ file: t.rel, exact, shape, notes, best, bestScore });
        }
        rows.sort((a, b) => b.bestScore - a.bestScore || b.notes - a.notes || b.shape - a.shape);

        const pct = (x) => (x * 100).toFixed(0).padStart(3) + "%";
        console.log(`compared ${theirs.length} Lua files of ${target} with ${ours.length} of ours (libraries skipped)\n`);
        console.log("exact shape notes  their file  ->  most similar file of ours");
        for (const r of rows) {
            if (!all && !r.best && r.notes === 0) continue;
            console.log(`${pct(r.exact)}  ${pct(r.shape)}  ${String(r.notes).padStart(4)}   ${r.file}` +
                (r.best ? `  ->  ${r.best} (${pct(r.bestScore).trim()})` : ""));
        }
        const exact = nExact ? sumExact / nExact : 0, shape = nShape ? sumShape / nShape : 0;
        const strong = rows.filter((r) => r.bestScore >= 0.5).length;
        console.log(`\nwhole addon: exact ${pct(exact).trim()}, shape ${pct(shape).trim()}, ` +
            `${noteHits} of our comment lines word for word, ${strong} file(s) at least half like one of ours`);
        let verdict;
        if (noteHits >= 5 || strong >= 3) verdict = "COPY: large parts are our code";
        else if (noteHits >= 1 || strong >= 1) verdict = "PARTS: some of our code is in there, look at the files above";
        else verdict = "CLEAN: nothing of ours found";
        console.log("RESULT: " + verdict);
    } finally {
        if (tmp) fs.rmSync(tmp, { recursive: true, force: true });
    }
}

main();
