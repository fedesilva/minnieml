#include "tree_sitter/parser.h"

// These token IDs must match the order of the externals array in grammar.js.
enum TokenType { DOC_COMMENT, FLOAT_LITERAL, DOUBLE_LITERAL };

static bool digit(int32_t c) { return c >= '0' && c <= '9'; }

// Scan a decimal with optional leading digits and a required fractional part.
// An adjacent D at a word boundary makes it a Double. Keep the Float endpoint
// so a D that starts a longer word stays with that word.
static bool scan_decimal(TSLexer *lexer, const bool *valid_symbols) {
  while (digit(lexer->lookahead)) lexer->advance(lexer, false);
  if (lexer->lookahead != '.') return false;
  lexer->advance(lexer, false);
  if (!digit(lexer->lookahead)) return false;
  while (digit(lexer->lookahead)) lexer->advance(lexer, false);
  lexer->mark_end(lexer);

  if (valid_symbols[DOUBLE_LITERAL] && lexer->lookahead == 'D') {
    lexer->advance(lexer, false);
    const int32_t c = lexer->lookahead;
    if (!digit(c) && !(c >= 'a' && c <= 'z') && !(c >= 'A' && c <= 'Z') && c != '_') {
      lexer->mark_end(lexer);
      lexer->result_symbol = DOUBLE_LITERAL;
      return true;
    }
  }

  lexer->result_symbol = FLOAT_LITERAL;
  return valid_symbols[FLOAT_LITERAL];
}

void *tree_sitter_mml_external_scanner_create(void) { return NULL; }
void tree_sitter_mml_external_scanner_destroy(void *payload) { (void)payload; }
unsigned tree_sitter_mml_external_scanner_serialize(void *payload, char *buffer) {
  (void)payload;
  (void)buffer;
  return 0;
}
void tree_sitter_mml_external_scanner_deserialize(void *payload, const char *buffer,
                                               unsigned length) {
  (void)payload;
  (void)buffer;
  (void)length;
}

bool tree_sitter_mml_external_scanner_scan(void *payload, TSLexer *lexer,
                                         const bool *valid_symbols) {
  (void)payload;
  while (lexer->lookahead == ' ' || lexer->lookahead == '\t' ||
         lexer->lookahead == '\n' || lexer->lookahead == '\r') {
    lexer->advance(lexer, true);
  }
  if (lexer->lookahead != '/') {
    return (valid_symbols[FLOAT_LITERAL] || valid_symbols[DOUBLE_LITERAL]) &&
           scan_decimal(lexer, valid_symbols);
  }
  if (!valid_symbols[DOC_COMMENT]) return false;
  lexer->advance(lexer, false);
  if (lexer->lookahead != '*') return false;
  lexer->advance(lexer, false);

  // Documentation comments can nest.
  unsigned depth = 1;
  while (!lexer->eof(lexer)) {
    const int32_t current = lexer->lookahead;
    lexer->advance(lexer, false);
    if (current == '/' && lexer->lookahead == '*') {
      lexer->advance(lexer, false);
      depth++;
    } else if (current == '*' && lexer->lookahead == '/') {
      lexer->advance(lexer, false);
      if (--depth == 0) {
        lexer->mark_end(lexer);
        lexer->result_symbol = DOC_COMMENT;
        return true;
      }
    }
  }
  return false;
}
