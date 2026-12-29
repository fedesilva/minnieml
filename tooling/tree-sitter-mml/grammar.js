// Expressions retain term order: MML resolves user-defined operators in semantic analysis.
module.exports = grammar({
  name: 'mml',

  extras: $ => [/\s/, $.line_comment, $.doc_comment],
  externals: $ => [$.doc_comment, $.float, $.double],
  word: $ => $.identifier,

  conflicts: $ => [[$.parameter, $._atom], [$.body], [$._type, $.function_type]],

  rules: {
    source_file: $ => seq(optional($.link_directive), repeat($._declaration)),

    _declaration: $ => choice(
      $.let_declaration, $.function_declaration, $.operator_declaration,
      $.struct_declaration, $.type_declaration, $.protocol_declaration,
      $.instance_declaration,
    ),

    visibility: _ => choice('pub', 'prot', 'priv'),
    let_declaration: $ => seq(
      optional($.visibility), 'let', field('name', $.identifier),
      optional($.type_ascription), '=', field('value', $.expression), ';',
    ),
    function_declaration: $ => seq(
      optional($.visibility), optional('inline'), 'fn', field('name', $.identifier),
      $.parameters, optional($.type_ascription), optional($.where_clause),
      '=', field('body', $.body), ';',
    ),
    local_function: $ => seq(
      'fn', optional('~'), field('name', $.identifier), $.parameters,
      optional($.type_ascription), optional($.where_clause), '=', field('body', $.body), ';',
    ),
    operator_declaration: $ => seq(
      optional($.visibility), optional('inline'), 'op',
      field('name', choice($.operator, $.identifier)), $.parameters,
      optional($.type_ascription), optional($.integer), optional($.associativity),
      '=', field('body', $.body), ';',
    ),
    associativity: _ => choice('left', 'right'),
    parameters: $ => seq('(', optional(commaSep1($.parameter)), ')'),
    parameter: $ => seq(optional('=>'), optional('~'), field('name', $.identifier), optional($.type_ascription)),

    protocol_declaration: $ => seq(
      optional($.visibility), 'protocol', field('name', $.type_identifier),
      field('parameter', $.type_variable), optional($.where_clause), '=',
      repeat(choice($.function_signature, $.operator_signature)), ';',
    ),
    where_clause: $ => seq('where', commaSep1($.type_variable_constraints)),
    type_variable_constraints: $ => seq(
      field('variable', $.type_variable), ':', field('protocol', $._type_name),
      repeat(seq('&', field('protocol', $._type_name))),
    ),
    function_signature: $ => seq(
      'fn', field('name', $.identifier), $.parameters, $.type_ascription, optional($.where_clause), ';',
    ),
    operator_signature: $ => seq(
      'op', field('name', choice($.operator, $.identifier)), $.parameters,
      $.type_ascription, optional($.integer), optional($.associativity), optional($.where_clause), ';',
    ),
    instance_declaration: $ => seq(
      'instance', field('protocol', $.type_identifier), field('type', $._type), '=',
      repeat(choice($.function_declaration, $.operator_declaration)), ';',
    ),

    struct_declaration: $ => seq(
      optional($.visibility), 'struct', field('name', $.type_identifier), $.fields, ';',
    ),
    fields: $ => seq('{', optional(commaSep1($.field)), '}'),
    field: $ => seq(field('name', $.identifier), $.type_ascription),
    type_declaration: $ => seq(
      optional($.visibility), 'type', field('name', $.type_identifier), '=',
      choice($._type, $.native_type), ';',
    ),
    type_ascription: $ => seq(':', $._type),
    _type: $ => choice($._type_atom, $.array_type, $.function_type),
    _type_atom: $ => choice($.type_identifier, $.type_variable, $.grouped_type),
    array_type: $ => seq($._array_name, field('element', $._type_atom)),
    _array_name: $ => alias('Array', $.type_identifier),
    _type_name: $ => choice($.type_identifier, $._array_name),
    grouped_type: $ => seq('(', $._type, ')'),
    function_type: $ => prec.dynamic(1, prec.right(seq(
      optional('=>'), choice($._type_atom, $.array_type), '->', $._type,
    ))),

    link_directive: $ => seq('@link', '[', commaSep1($.string), ']', ';'),
    native_type: $ => seq('@metal:repr', choice(
      seq($.native_attributes, optional($.fields)), $.fields,
    )),
    native_expression: $ => choice(
      prec.right(seq('@metal:ffi', optional($.native_attributes))),
      seq('@metal:tpl', $.native_template_attributes),
    ),
    native_template_attributes: $ => seq('[', $.string, repeat(seq(',', $.native_attribute)), ']'),
    native_attributes: $ => seq('[', commaSep1($.native_attribute), ']'),
    native_attribute: $ => seq(
      field('name', $.identifier), '=',
      field('value', choice($.string, $.identifier, $.native_pointer)),
    ),
    native_pointer: $ => seq('*', $.identifier),

    body: $ => repeat1(choice($.local_binding, $.local_function, $.expression_statement)),
    local_binding: $ => seq(
      'let', field('name', $.identifier), optional($.type_ascription), '=', $.expression, ';',
    ),
    expression_statement: $ => seq($.expression, ';'),
    expression: $ => repeat1($._term),
    _term: $ => seq($._atom, optional($.type_ascription)),
    _atom: $ => choice(
      $.identifier, $.type_identifier, $.operator, alias('=>', $.operator),
      // Preserve longer operators even where a by-name marker can begin a lambda.
      alias(token(/=>[=!#$%^&*+<>?\/\\|.\-]+/), $.operator),
      $.integer, $.float, $.double, $.string,
      $.boolean, $.unit, $.hole, $.placeholder, $.group, $.tuple, $.array,
      $.lambda, $.conditional, $.selection, $.index, $.native_expression,
    ),
    group: $ => seq('(', optional($.body), $.expression, ')'),
    tuple: $ => seq('(', $.expression, repeat1(seq(',', $.expression)), ')'),
    array: $ => seq('[', optional(commaSep1($.expression)), ']'),
    _selectable: $ => choice(
      $.identifier, $.type_identifier, $.group, $.array, $.selection, $.index,
    ),
    index: $ => prec.left(2, seq(
      field('value', $._selectable), choice('.[', '.!['), field('index', $.expression), ']',
    )),
    selection: $ => prec.left(2, seq(
      field('value', $._selectable),
      token.immediate('.'), field('field', alias(token.immediate(/[a-z][a-zA-Z0-9_]*/), $.identifier)),
    )),
    lambda: $ => seq(
      optional('~'), '{', optional(seq(commaSep1($.parameter), '->')),
      choice($.body, seq(optional($.body), $.expression)), '}',
    ),
    conditional: $ => prec.right(seq(
      'if', field('condition', $.expression), 'then', field('consequence', $.body),
      repeat($.elif_clause), optional($.else_clause),
    )),
    elif_clause: $ => seq('elif', $.expression, 'then', $.body),
    else_clause: $ => seq('else', $.body),

    identifier: _ => /[a-z][a-zA-Z0-9_]*/,
    type_identifier: _ => /[A-Z][a-zA-Z0-9]*/,
    type_variable: _ => /'[A-Z][a-zA-Z0-9]*/,
    operator: _ => token(prec(-1, /[=!#$%^&*+<>?\/\\|.\-]+/)),
    integer: _ => /[0-9]+/,
    string: _ => seq('"', optional(/[^\"]+/), '"'),
    boolean: _ => choice('true', 'false'),
    unit: _ => '()',
    hole: _ => '???',
    placeholder: _ => '_',
    line_comment: _ => token(prec(2, seq('//', /[^\n]*/))),
  },
});

function commaSep1(rule) {
  return seq(rule, repeat(seq(',', rule)));
}
