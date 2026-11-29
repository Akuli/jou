#!/bin/bash

set -e -o pipefail

if [ $# -gt 2 ] || [[ "$1" =~ ^- ]]; then
    echo "Usage: $0 [FILTER]"
    exit 2
fi
filter="$1"

skip_array=(
    tests/syntax_error/and_or_chaining.jou
    tests/syntax_error/arg_after_dotdotdot_funcptr.jou
    tests/syntax_error/arg_after_dotdotdot.jou
    tests/syntax_error/arg_default.jou
    tests/syntax_error/array_length_from_type.jou
    tests/syntax_error/array_size.jou
    tests/syntax_error/arrow_field.jou
    tests/syntax_error/arrow_method.jou
    tests/syntax_error/assign_to_None.jou
    tests/syntax_error/bad_argument_name.jou
    tests/syntax_error/bad_array.jou
    tests/syntax_error/bad_byte.jou
    tests/syntax_error/bad_class_field_name.jou
    tests/syntax_error/bad_class_name.jou
    tests/syntax_error/bad_enum_member.jou
    tests/syntax_error/bad_expression.jou
    tests/syntax_error/bad_field.jou
    tests/syntax_error/bad_function_name_after_def.jou
    tests/syntax_error/bad_method_name_after_def.jou
    tests/syntax_error/bad_statement.jou
    tests/syntax_error/bad_toplevel_statement.jou
    tests/syntax_error/bad_type.jou
    tests/syntax_error/bad_union_member_name.jou
    tests/syntax_error/bin.jou
    tests/syntax_error/call_missing_comma.jou
    tests/syntax_error/c_and.jou
    tests/syntax_error/chained_eq.jou
    tests/syntax_error/chained_le.jou
    tests/syntax_error/class_default.jou
    tests/syntax_error/class_init_js_syntax.jou
    tests/syntax_error/class_missing_type.jou
    tests/syntax_error/c_not.jou
    tests/syntax_error/const_missing_name.jou
    tests/syntax_error/c_or.jou
    tests/syntax_error/declare_global_with_value.jou
    tests/syntax_error/dot_after_e.jou
    tests/syntax_error/dotdotdot_dotdotdot_funcptr.jou
    tests/syntax_error/dotdotdot_dotdotdot.jou
    tests/syntax_error/double_5point_exp.jou
    tests/syntax_error/double_5point.jou
    tests/syntax_error/double_assignment_comma_typed.jou
    tests/syntax_error/double_assignment_comma_untyped.jou
    tests/syntax_error/double_assignment.jou
    tests/syntax_error/double_not.jou
    tests/syntax_error/double_plus.jou
    tests/syntax_error/double_point5_exp.jou
    tests/syntax_error/double_point5.jou
    tests/syntax_error/double_with_E.jou
    tests/syntax_error/double_with_letters_after.jou
    tests/syntax_error/ee.jou
    tests/syntax_error/else_if.jou
    tests/syntax_error/empty_byte_literal.jou
    tests/syntax_error/empty_decorator.jou
    tests/syntax_error/first_line_indent.jou
    tests/syntax_error/float.jou
    tests/syntax_error/funcptr.jou
    tests/syntax_error/funcptr_junk_after_arg.jou
    tests/syntax_error/funcptr_named_arg.jou
    tests/syntax_error/generic_bad_typevar.jou
    tests/syntax_error/generic_missing_comma_define.jou
    tests/syntax_error/generic_missing_comma_use.jou
    tests/syntax_error/generic_zero_params_define.jou
    tests/syntax_error/global_missing_type_and_value.jou
    tests/syntax_error/hex.jou
    tests/syntax_error/import1.jou
    tests/syntax_error/import_missing_dot.jou
    tests/syntax_error/import_missing_quotes.jou
    tests/syntax_error/import_with_extra_crap_at_end.jou
    tests/syntax_error/indentation_after_blank_lines.jou
    tests/syntax_error/indentation_not4.jou
    tests/syntax_error/indexing.jou
    tests/syntax_error/keyword_bool.jou
    tests/syntax_error/keyword_byte.jou
    tests/syntax_error/keyword_double.jou
    tests/syntax_error/keyword_float.jou
    tests/syntax_error/keyword_int16.jou
    tests/syntax_error/keyword_int32.jou
    tests/syntax_error/keyword_int64.jou
    tests/syntax_error/keyword_int8.jou
    tests/syntax_error/keyword_int.jou
    tests/syntax_error/keyword_uint16.jou
    tests/syntax_error/keyword_uint32.jou
    tests/syntax_error/keyword_uint64.jou
    tests/syntax_error/keyword_uint8.jou
    tests/syntax_error/let_without_type.jou
    tests/syntax_error/let_with_type.jou
    tests/syntax_error/local_var_comma.jou
    tests/syntax_error/local_vars_comma_assign.jou
    tests/syntax_error/local_vars_comma.jou
    tests/syntax_error/L_suffix.jou
    tests/syntax_error/mark_print_as_public.jou
    tests/syntax_error/match_bad_case.jou
    tests/syntax_error/match_bad_case_parens.jou
    tests/syntax_error/match_bad_with.jou
    tests/syntax_error/match_no_case_keyword.jou
    tests/syntax_error/match_underscore_not_last.jou
    tests/syntax_error/mismatched_close_brace.jou
    tests/syntax_error/missing_args_function.jou
    tests/syntax_error/missing_args_method.jou
    tests/syntax_error/missing_arg_type.jou
    tests/syntax_error/missing_array_size_byte.jou
    tests/syntax_error/missing_array_size_class.jou
    tests/syntax_error/missing_colon.jou
    tests/syntax_error/missing_end_quote_in_byte.jou
    tests/syntax_error/missing_end_quote_in_string.jou
    tests/syntax_error/missing_field_names.jou
    tests/syntax_error/missing_global_keyword_type_and_value.jou
    tests/syntax_error/missing_global_keyword_type.jou
    tests/syntax_error/missing_global_keyword_value.jou
    tests/syntax_error/missing_indentation.jou
    tests/syntax_error/missing_number_after_e.jou
    tests/syntax_error/missing_number_after_eminus.jou
    tests/syntax_error/missing_return_type_funcptr.jou
    tests/syntax_error/missing_return_type_function.jou
    tests/syntax_error/missing_return_type_method.jou
    tests/syntax_error/missing_second_equal_sign.jou
    tests/syntax_error/missing_self.jou
    tests/syntax_error/multidot_float.jou
    tests/syntax_error/no_break_space.jou
    tests/syntax_error/None_as_value.jou
    tests/syntax_error/number_underscore_prefix_hex.jou
    tests/syntax_error/number_underscore_prefix_oct.jou
    tests/syntax_error/number_underscore_suffix_hex.jou
    tests/syntax_error/number_underscore_suffix.jou
    tests/syntax_error/number_underscore_suffix_oct.jou
    tests/syntax_error/overlong_char.jou
    tests/syntax_error/parentheses_array_count.jou
    tests/syntax_error/parentheses_array_end.jou
    tests/syntax_error/parentheses_embed_binary_file.jou
    tests/syntax_error/parentheses_embed_text_file.jou
    tests/syntax_error/parentheses_enum_count.jou
    tests/syntax_error/parentheses_sizeof.jou
    tests/syntax_error/python_cast_byte.jou
    tests/syntax_error/python_cast_int64.jou
    tests/syntax_error/python_cast_int.jou
    tests/syntax_error/python_cast_uint64.jou
    tests/syntax_error/python_style_for.jou
    tests/syntax_error/python_style_unpack.jou
    tests/syntax_error/self_not_first.jou
    tests/syntax_error/string_bad_hex.jou
    tests/syntax_error/string_continue_on_next_line.jou
    tests/syntax_error/string_zero_byte_hex.jou
    tests/syntax_error/string_zero_byte.jou
    tests/syntax_error/tab.jou
    tests/syntax_error/ternary.jou
    tests/syntax_error/too_many_closing_parens.jou
    tests/syntax_error/too_many_opening_parens.jou
    tests/syntax_error/triple_equals.jou
    tests/syntax_error/triple_not_equals.jou
    tests/syntax_error/type_bad_parentheses.jou
    tests/syntax_error/typedef_bad_name.jou
    tests/syntax_error/typedef_bad_type.jou
    tests/syntax_error/typedef_c_syntax.jou
    tests/syntax_error/typedef_missing_eq.jou
    tests/syntax_error/union_1only.jou
    tests/syntax_error/union_default.jou
    tests/syntax_error/unknown_escape_ascii.jou
    tests/syntax_error/unknown_escape_multibyte.jou
    tests/syntax_error/unnecessary_quote_escape_byte.jou
    tests/syntax_error/unnecessary_quote_escape_string.jou
    tests/syntax_error/unnecessary_zero.jou
    tests/syntax_error/utf8_multibyte_char.jou
    tests/syntax_error/var_without_type.jou
    tests/syntax_error/var_with_type.jou
    tests/syntax_error/zig_array_type.jou
    tests/syntax_error/zig_pointer_type.jou
)

mkdir -p tmp/compiler_vs_langserver
make jou joulsp

function add_headers() {
    local s="$(cat)"
    printf "Content-Length: %s\r\n\r\n%s" $(printf "%s" "$s" | wc -c) "$s"
}

oks=0
fails=0
skips=0

for joufile in tests/syntax_error/*.jou; do
    skip_joufile=no
    for skip in "${skip_array[@]}"; do
        if [ "$joufile" = "$skip" ] || ! [[ "$joufile" == *"$filter"* ]]; then
            skip_joufile=yes
        fi
    done

    if [ $skip_joufile = yes ]; then
        #echo "Skipping $joufile"
        ((++skips))
        continue
    fi

    echo "Checking $joufile..."

    (./jou "$joufile" || true) 2> tmp/compiler_vs_langserver/compiler.txt

    (
        echo '
        {
            "jsonrpc": "2.0",
            "id": 1,
            "method": "initialize",
            "params": {
                "processId": null,
                "rootUri": null,
                "capabilities": {}
            }
        }
        ' | add_headers

        cat "$joufile" | jq --arg uri "file://$(pwd)/$joufile" --arg size $(cat "$joufile" | wc -c) -Rs '
        {
            "jsonrpc": "2.0",
            "method": "textDocument/didOpen",
            "params": {
                "textDocument": {
                    "uri": $uri,
                    "languageId": "jou",
                    "version": 1,
                    "text": .
                }
            }
        }
        ' | add_headers
    ) \
        | (./joulsp 2> >(grep -v "jou langserver error: stdin was closed" >&2) || true) \
        | grep '"method":"textDocument/publishDiagnostics"' \
        | jq -r --arg joufile "$joufile" '.params.diagnostics[] | "compiler error in file \"\($joufile)\", line \(.range.start.line + 1): \(.message)"' \
        > tmp/compiler_vs_langserver/langserver.txt

    if diff -u --color=always tmp/compiler_vs_langserver/{compiler,langserver}.txt; then
        echo "  ok"
        ((++oks))
    else
        echo ""
        ((++fails))
    fi
done

echo ""
echo ""

echo -n "$oks ok"
if [ $fails != 0 ]; then
    echo -n ", $fails failed"
fi
if [ $skips != 0 ]; then
    echo -n ", $skips skipped"
fi
echo ""

[ $fails == 0 ] || exit 1
