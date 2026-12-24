const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const textmate = require('vscode-textmate');
const oniguruma = require('vscode-oniguruma');

let grammar;

test.before(async () => {
    await oniguruma.loadWASM(fs.readFileSync(require.resolve('vscode-oniguruma/release/onig.wasm')));
    const extensionPath = process.env.MML_VSCODE_EXTENSION || path.join(__dirname, '..');
    const grammarPath = path.join(extensionPath, 'syntaxes/mml.tmLanguage.json');
    const registry = new textmate.Registry({
        onigLib: Promise.resolve({
            createOnigScanner: patterns => new oniguruma.OnigScanner(patterns),
            createOnigString: value => new oniguruma.OnigString(value)
        }),
        loadGrammar: async () => textmate.parseRawGrammar(fs.readFileSync(grammarPath, 'utf8'), grammarPath)
    });
    test.after(() => registry.dispose());
    grammar = await registry.loadGrammar('source.mml');
});

test('numeric scopes cover complete decimal literals and respect the Double suffix', () => {
    const fixtures = require('../../test/numeric-highlighting.json');
    for (const [kind, values] of Object.entries(fixtures)) {
        for (const value of values) {
            const prefix = 'let n = ';
            const { tokens } = grammar.tokenizeLine(prefix + value + ';', textmate.INITIAL);
            if (kind === 'notDouble') {
                assert.ok(!tokens.some(t => t.scopes.includes('constant.numeric.double.mml')), value);
            } else {
                const token = tokens.find(t => t.startIndex === prefix.length);
                assert.equal(token?.endIndex, prefix.length + value.length, value);
                assert.ok(token.scopes.includes(`constant.numeric.${kind}.mml`), value);
            }
        }
    }
});

test('a leading-dot decimal can immediately follow an identifier', () => {
    for (const name of ['f', 'id2']) {
        for (const [value, kind] of [['.5D', 'double'], ['.5', 'float']]) {
            const text = name + value;
            const { tokens } = grammar.tokenizeLine(text + ';', textmate.INITIAL);
            const [identifier, number] = tokens;
            assert.equal(identifier.startIndex, 0, text);
            assert.equal(identifier.endIndex, name.length, text);
            assert.ok(identifier.scopes.includes('variable.parameter.mml'), text);
            assert.equal(number.startIndex, name.length, text);
            assert.equal(number.endIndex, text.length, text);
            assert.ok(number.scopes.includes(`constant.numeric.${kind}.mml`), text);
        }
    }
});

test('constraint keywords retain context across headers, comments, and ordinary identifiers', () => {
    const fixtures = require('../../test/constraint-highlighting.json');
    let stack = textmate.INITIAL;
    for (const { text, words } of fixtures) {
        const result = grammar.tokenizeLine(text, stack);
        stack = result.ruleStack;
        for (const [word, expected] of Object.entries(words)) {
            const matches = [...text.matchAll(new RegExp(`\\b${word}\\b`, 'g'))];
            assert.equal(matches.length, expected.length);
            matches.forEach((match, i) => {
                const token = result.tokens.find(t => t.startIndex <= match.index && t.endIndex > match.index);
                assert.equal(token.scopes.some(s => s.startsWith('keyword.')), expected[i], `${text} at ${match.index}: ${token.scopes}`);
            });
        }
    }
    // Each malformed header starts a separate document; later declarations must recover.
    for (const broken of ['fn broken(x: Int = x;;', 'fn broken(x: (Int -> Int;', 'fn broken(x: Int']) {
        const lines = [broken, "fn fine(value: 'T): Int where 'T: Read = 1;;", 'let n = 2;'];
        let recoveryStack = textmate.INITIAL;
        for (const [line, text] of lines.entries()) {
            const result = grammar.tokenizeLine(text, recoveryStack);
            recoveryStack = result.ruleStack;
            if (line === 0) continue;
            for (const match of text.matchAll(/\b(fn|where|let|[12])\b/g)) {
                const token = result.tokens.find(t => t.startIndex <= match.index && t.endIndex > match.index);
                const scope = /^[12]$/.test(match[0]) ? 'constant.numeric.' : 'keyword.';
                assert.ok(token.scopes.some(s => s.startsWith(scope)), `${broken} → ${text} at ${match.index}: ${token.scopes}`);
            }
        }
    }
});
