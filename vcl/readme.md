# VCL test cases

`vcl-tests.json` tests VCL (ValueSet Compose Language) parsers: https://build.fhir.org/ig/FHIR/ig-guidance/en/vcl.html.
Each case is an expression (`vcl`), and either the `ValueSet.compose` it is (`compose`), or `error: true` -
the expression is not valid VCL (the message isn't tested). Used by the VCL parsers in
org.hl7.fhir.core (`VCLParser`, in org.hl7.fhir.r5 and org.hl7.fhir.model) and in FHIRsmith
(`vcl/vcl-parser.js`).

A parser passes a case when its compose, as JSON, is the same as `compose` (the same includes and
excludes, in the same order, each with the same properties; property order within an object doesn't
matter; empty lists are left out). Every implicit value set URL in it should also parse.

## Parsing

The grammar, with the lexer taking the longest match (so `A-B` is one code: `A - B` is an exclusion),
and these differences:

* a URI doesn't contain `;`, `,` or `^` (the grammar's URI characters include them, so that
  `^http://a/vs1;^http://a/vs2` would be a single URI)
* a version (`uri|version`) ends at `|`, `(`, `)`, `;`, `,` or white space (the grammar's `~[|()]*` would
  run on to the end of `^http://a/vs|1;^http://a/vs2`)

White space is spaces and tabs; a newline is an error. A quoted value escapes `"` and `\` only.

## Meaning, and the compose

* A `(system)` scope applies to the sub-expression after it - only that one (`(S)a;b`: b has no
  system) - and carries into brackets inside it, unless they have a scope of their own.
  `uri|version` gives the include's system and version.
* `;` is a union: each part is an include of its own, except that parts that are only codes, in the
  same system and version, are one include.
* `,` is an intersection: one include, with the parts' system, their codes (the codes in all of the
  parts that list codes), their filters and their value sets - all of which an include requires a
  code to meet. `*` adds nothing.
* `-` at the top is the excludes (`compose.exclude`), given by the same rules.
* `(system)*` is all of the system: an include with just the system.
* Whatever one include can't hold - a union with anything but codes in one system, or an exclusion,
  inside an intersection; an exclusion anywhere but the top; a part in another system; codes that no
  other part's codes have (an include can't be empty) - is an include of the implicit value set for
  that sub-expression: `include.valueSet` is `http://fhir.org/VCL?v1=` and the sub-expression. Where the
  sub-expression's system comes from a scope outside it, it is written `(system)(sub-expression)`.
* A filter's value: a code, the quoted value, a list of codes as `a,b`, or a URI; a list of filters is
  the implicit value set of the codes that pass them all.
* The operator "of" (`codes.property`) is a filter with op `=` and the R6 extension
  `http://hl7.org/fhir/6.0/StructureDefinition/extension-ValueSet.compose.include.filter.op` (`valueCode: of`, on `_op`). Its
  value: the code, `a,b`, `*`, the URI, or the implicit value set of a list of filters.

## Implicit value set URLs

So that they are the same from every parser, the sub-expression is written in a canonical form: no
white space; a code quoted only when it isn't a simple code; a union, intersection or exclusion
inside another in brackets; each side of an exclusion in brackets (`(a)-(b)`); a scope followed by
brackets around anything but a single code, filter, `*` or value set. It is then percent-encoded:
every character but the unreserved ones (RFC 3986: `A-Z a-z 0-9 - . _ ~`) as `%XX` of its UTF-8
bytes, in upper case.
