# JSON Parsing

This page documents parsing JSON.
See [json-building.md](json-building.md) if you want to create a string of JSON.

TL;DR:

```python
import "stdlib/json.jou"
import "stdlib/io.jou"
import "stdlib/mem.jou"

def main() -> int:
    json = "{\"number\": 123, \"nothing\": null, \"nope\": false, \"message\": \"hello\", \"array\": [1.2, 3.4, 5.6], \"object\": {\"a\":7, \"b\":8, \"c\":9}}"

    # Validating (may or may not be necessary depending on your use case)
    if json_is_valid(json):
        puts("is valid")  # Output: is valid

    # Getting a number
    printf("%d\n", json_to_int(json_get(json, "number"), -1))  # Output: 123
    printf("%d\n", json_to_int(json_get(json, "doesnt_exist_lol"), -1))  # Output: -1

    # Getting a number
    printf("%f\n", json_to_double(json_get(json, "number")))  # Output: 123.000000

    # Getting null
    if json_is_null(json_get(json, "nothing")):
        puts("found the null")  # Output: found the null

    # Getting a boolean
    if json_is_true(json_get(json, "nope")):
        puts("this does not get printed")
    if json_is_false(json_get(json, "nope")):
        puts("this gets printed")  # Output: this gets printed

    # Getting a string
    message = json_to_string(json_get(json, "message"))
    puts(message)  # Output: hello
    free(message)

    # Comparing a string in JSON directly with a Jou string
    if json_equals_string(json_get(json, "message"), "hello"):
        puts("it's hello")  # Output: it's hello

    # Looping through an array
    # Output: 1.200000
    # Output: 3.400000
    # Output: 5.600000
    for j = json_array_first(json_get(json, "array")); j != NULL; j = json_array_next(j):
        printf("%f\n", json_to_double(j))

    # Looping through an object
    # Output: a --> 7.000000
    # Output: b --> 8.000000
    # Output: c --> 9.000000
    for j = json_object_first(json_get(json, "object")); j != NULL; j = json_object_next(j):
        key = json_to_string(j)
        printf("%s --> %f\n", key, json_to_double(json_object_value(j)))
        free(key)

    return 0
```

| Function                          | Return type               | Return value                                      |
|-----------------------------------|---------------------------|---------------------------------------------------|
| `json_array_first(json)`          | `byte*` (JSON)            | pointer into `json` or NULL                       |
| `json_array_next(json)`           | `byte*` (JSON)            | pointer into `json` or NULL                       |
| `json_object_first(json)`         | `byte*` (JSON)            | pointer into key in `json` or NULL                |
| `json_object_next(json)`          | `byte*` (JSON)            | pointer into key in `json` or NULL                |
| `json_object_value(json)`         | `byte*` (JSON)            | pointer into value in `json` or NULL              |
| `json_get(json, key)`             | `byte*` (JSON)            | pointer into value in `json` or NULL              |
| `json_to_double(json)`            | `double`                  | value in `json` or NaN                            |
| `json_to_int(json, fallback)`     | `int`                     | value in `json` or `fallback`                     |
| `json_to_int64(json, fallback)`   | `int64`                   | value in `json` or `fallback`                     |
| `json_to_uint64(json, fallback)`  | `uint64`                  | value in `json` or `fallback`                     |
| `json_to_string(json)`            | `byte*` (needs `free()`)  | new copy of string in `json` or NULL              |
| `json_equals_string(json, s)`     | `bool`                    | `True` if `json` points at `s` as a JSON string   |
| `json_is_true(json)`              | `bool`                    | `True` if `json` points at a JSON `true`          |
| `json_is_false(json)`             | `bool`                    | `True` if `json` points at a JSON `false`         |
| `json_is_null(json)`              | `bool`                    | `True` if `json` points at a JSON `null`          |
| `json_is_valid(json)`             | `bool`                    | `True` if `json` is valid JSON                    |


## Finding values in JSON

Unlike most other JSON libraries, Jou's JSON library does **not**
create a new data structure in memory to represent your entire JSON and everything inside it.
Instead, it simply navigates the string of JSON by passing around
[pointers to the string](tutorial.md#more-about-strings).

For example, let's say that you have a string of JSON that looks like `{"a": 1, "b": 2, "c": 3}`,
and you want to get the value of `2` from it.
The `json_get()` function returns a pointer to the `2`,
which appears as the string `2, "c": 3}` when printed.
Functions like `json_to_double()` extract values from there,
and ignore the rest of the JSON at the end of the string, if any.
For example:

```python
import "stdlib/json.jou"
import "stdlib/io.jou"

def main() -> int:
    json = "{\"a\": 12, \"b\": 34, \"c\": 56}"
    pointer_to_b = json_get(json, "b")
    if pointer_to_b == NULL:
        puts("not found")
    else:
        puts(pointer_to_b)                            # Output: 34, "c": 56}
        printf("%f\n", json_to_double(pointer_to_b))  # Output: 34.000000
    return 0
```

This approach seems weird at first, but it is simpler than
creating a data structure to represent an arbitrary JSON value.

The `json_get()` function correctly understands the structure of JSON.
For example, `json_get()` never finds a key from a nested object.
Here an "object" means a JSON object, such as `{"a":1,"b":2}`.
In the example below, it returns `NULL` for not found:

```python
import "stdlib/json.jou"
import "stdlib/io.jou"

def main() -> int:
    json = "{\"a\": 1, \"nested\": {\"b\": 2, \"c\": 3}}"
    pointer_to_b = json_get(json, "b")
    if pointer_to_b == NULL:
        puts("not found")  # Output: not found
    else:
        puts(pointer_to_b)
        printf("%f\n", json_to_double(pointer_to_b))
    return 0
```

Once you have found the value you want, you can use these functions to parse it:

- `json_is_true(json: byte*) -> bool` returns `True` if `json` points at a `true` JSON value.
- `json_is_false(json: byte*) -> bool` returns `True` if `json` points at a `false` JSON value.
- `json_is_null(json: byte*) -> bool` returns `True` if `json` points at a `null` JSON value.
    Note that this checks for the JSON value `null`, not the Jou `NULL` pointer:
    `json_is_null("null")` returns `True` but `json_is_null(NULL)` returns `False`.
- `json_to_double(json: byte*) -> double` gets a `double` value from a JSON number.
    If `json` doesn't start with a JSON number, this function returns NaN.
    To check for NaN, you can use the `isnan()` function in [stdlib/math.jou](../stdlib/math.jou).
    See also [the notes about numbers below](#notes-about-numbers).
- `json_to_int(json: byte*, fallback: int) -> int` gets an `int` value from a JSON number.
    The given `fallback` value is returned if
    `json` doesn't start with a JSON number,
    the JSON number represents a non-integer value, or
    the JSON number is an integer but it doesn't fit in [Jou's `int` data type](types.md#integers).
- `json_to_int64(json: byte*, fallback: int64) -> int64` is like `json_to_int()`,
    but with `int64` (64-bit) instead of `int` (32-bit), so it works with bigger numbers.
- `json_to_uint64(json: byte*, fallback: uint64) -> uint64` is like `json_to_int()` and `json_to_int64()`,
    but with `uint64`. This function returns `fallback` also if the number in JSON is negative.
- `json_to_string(json: byte*) -> byte*` parses a string from JSON
    and returns it as `\0`-terminated UTF-8 (that is, a typical Jou string).
    If `json` doesn't start with a valid string, this function returns `NULL`.
    If the return value is not `NULL`, it must be `free()`d when you no longer need it.
    See also [the notes about strings below](#notes-about-strings).
- `json_equals_string(json: byte*, s: byte*) -> bool` checks
    whether `json` points at a JSON representation of a string `s`.
    For example, `json_equals_string("\"hello\"", "hello")` returns `True`.
    This is similar to using `json_to_string()` together with `strcmp()`,
    but this handles corner cases like `json` or `s` being `NULL`
    and does not allocate memory for a temporary string that would need to be freed.
    See also [the notes about strings below](#notes-about-strings).

Note that you cannot `free()` or otherwise destroy the original JSON string
until you have parsed the values you want,
because destroying the original string breaks pointers like `pointer_to_b` in the above example.


## Error handling

All JSON parsing functions handle `NULL` just like any other invalid input.
Many functions also return `NULL` when they encounter invalid input.
This means that calls to JSON parsing functions can be nested easily,
and if anything goes wrong, you just get some value that denotes an error.

For example, `json_get(NULL, key)` returns `NULL`,
so if you nest multiple calls to `json_get()`,
the result is `NULL` if any of them fails:

```python
import "stdlib/json.jou"
import "stdlib/io.jou"

def main() -> int:
    json = "{\"a\": {\"this is not b\": {\"c\": true}}}"

    if json_get(json_get(json_get(json, "a"), "b"), "c") == NULL:
        puts("not found")  # Output: not found

    if json_is_true(json_get(json_get(json_get(json, "a"), "b"), "c")):
        puts("yes")
    else:
        puts("no")  # Output: no

    return 0
```

On the other hand, if `json_get()` finds the value it's looking for,
it returns immediately and does not check the rest of the JSON,
so a bit surprisingly, the following works:

```python
import "stdlib/json.jou"
import "stdlib/io.jou"

def main() -> int:
    json = "{\"thing\": 123, this is totally not valid json at all!"
    printf("%f\n", json_to_double(json_get(json, "thing")))  # Output: 123.000000
    return 0
```

If this is a problem, you can check the JSON before you parse it.
The `json_is_valid(json: byte*) -> bool` function checks whether a string is valid JSON:

```python
import "stdlib/json.jou"
import "stdlib/io.jou"

def main() -> int:
    json = "{\"thing\": 123, this is totally not valid json at all!"
    if json_is_valid(json):
        printf("%f\n", json_to_double(json_get(json, "thing")))
    else:
        printf("Invalid json\n")  # Output: Invalid json
    return 0
```


## Looping through JSON arrays and objects

To access the items of a JSON array, use these functions:
- `json_array_first(json: byte*) -> byte*` finds the first item in a JSON array.
    If `json` doesn't start with a JSON array, this function returns `NULL`.
- `json_array_next(json: byte*) -> byte*` takes a pointer to a value inside a JSON array
    and returns a pointer to the next value.
    If `json` doesn't point at a JSON value, or it points at the last JSON value of an array,
    this function returns `NULL`.

These functions work nicely with Jou's [`for` loop syntax](loops.md#for-loop):

```python
import "stdlib/json.jou"
import "stdlib/io.jou"

def main() -> int:
    json = "{\"numbers\": [1.2, 3.4, 5.6]}"

    # Output: 1.200000
    # Output: 3.400000
    # Output: 5.600000
    for j = json_array_first(json_get(json, "numbers")); j != NULL; j = json_array_next(j):
        printf("%f\n", json_to_double(j))

    # Get the third number
    # Output: 5.600000
    printf("%f\n", json_to_double(json_array_next(json_array_next(json_array_first(json_get(json, "numbers"))))))

    return 0
```

Looping through an object is similar,
but note that [the `json_get()` function](#finding-values-in-json) is often more convenient.
In this context, an object means a JSON object, such as `{"a":1,"b":2}`.
- `json_object_first(json: byte*) -> byte*` finds the first key in a JSON object.
    If `json` doesn't start with a JSON object, this function returns `NULL`.
- `json_object_next(json: byte*) -> byte*` takes a pointer to a key inside a JSON object
    and returns a pointer to the next key.
    If `json` doesn't point at a key, or it points at the last key of an object,
    this function returns `NULL`.
- `json_object_value(json: byte*) -> byte*` takes a pointer to a key inside a JSON object
    and returns a pointer to the corresponding value.
    If `json` doesn't point at a key, this function returns `NULL`.

For example:

```python
import "stdlib/json.jou"
import "stdlib/io.jou"
import "stdlib/mem.jou"

def main() -> int:
    json = "{\"a\": 1, \"b\": 2, \"c\": 3}"

    # Output: a --> 1.000000
    # Output: b --> 2.000000
    # Output: c --> 3.000000
    for item = json_object_first(json); item != NULL; item = json_object_next(item):
        key = json_to_string(item)
        printf("%s --> %f\n", key, json_to_double(json_object_value(item)))
        free(key)

    return 0
```


## Notes about numbers

`Infinity`, `-Infinity` and `NaN` in JSON are fully supported.
They are not in the JSON spec, but many tools and libraries support them to some extent, so we support them too.
Please [create an issue on GitHub](https://github.com/Akuli/jou/issues/new)
if you need to disable this feature for some reason.

If you set the locale with C's `setlocale()` function, that may confuse `json_to_double()`.
For example, in the Finnish language,
the preferred way to write a number like 12.34 is with a comma, as in 12,34.
So, on my Finnish system, if I call C's `setlocale()` function like `setlocale(LC_ALL, "fi_FI.UTF-8")`,
then attempting to parse a `12.34` in JSON produces `12.0` instead of `12.34`,
because `json.jou` calls the C `atof()` function to parse the number,
and `atof()` does not understand the `.34` part of the number because it's expecting `,34`.
Some libraries (e.g. Gtk) call `setlocale()` automatically,
and that can also cause this problem.
Please [create an issue on GitHub](https://github.com/Akuli/jou/issues/new) if you run into this.
This does not affect `json_to_int()`, `json_to_int64()` or `json_to_uint64()`.
There is a similar problem with [building JSON](json-building.md#notes-about-numbers)
and [parsing TOML](toml.md#notes-about-numbers).

Let me know if you want me to add more variants of `json_to_int()`.


## Notes about strings

Because [Jou strings use the zero byte to mark the end](tutorial.md#more-about-strings),
it is currently not possible to distinguish between the JSON strings `"foo"` and `"foo\u0000bar"`.
Please [create an issue on GitHub](https://github.com/Akuli/jou/issues/new)
if this is a problem for you.

If a JSON string contains invalid UTF-8, or `\u` escapes that form invalid UTF-16,
it is considered as an invalid string:
`json_is_valid()` returns `False` for any JSON containing such strings,
`json_to_string()` returns `NULL`, and
functions like `json_get()` and `json_array_next()`
return `NULL` when they would need to move past these strings.


## Notes about arrays and objects

In this context, an "object" means a JSON object, such as `{"a":1,"b":2}`.

No more than **64 levels** of nested arrays and objects are supported.
JSON containing that much nesting is treated as invalid:
`json_is_valid()` return False, and
functions like `json_get()` and `json_array_next()`
return `NULL` when they would need to move past these values.
Please [create an issue on GitHub](https://github.com/Akuli/jou/issues/new)
if this is a problem for you.
It would be relatively easy to make this limit adjustable.
