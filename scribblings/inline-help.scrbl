#lang scribble/manual
@require[@for-label[inline-help
                    racket/base]]

@title{inline-help}
@author{Samuel B. Johnson}

@defmodule[inline-help]

Terminal documentation for Racket. When working on a remote machine or
in a terminal without a browser, Racket's built-in @racket[help] is
useless because it tries to open HTML docs in a web browser.
@racket[inline-help] provides a @racket[doc] macro that renders
documentation directly in the REPL with ANSI formatting.

@section{Quick Start}

Install the package:

@codeblock|{
raco pkg install inline-help
}|

Then in the REPL:

@codeblock|{
(require inline-help)
(doc map)
(doc define)
(doc string-join)
}|

@section{API Reference}

@defform*[((doc id)
           (doc id #:from module-path)
           (doc str))]{

Looks up and displays documentation for @racket[id] in the terminal.

@itemlist[

@item{@racket[(doc id)] --- Looks up @racket[id] in the @racket[racket]
module, which covers everything available in a standard @tt{#lang racket}
REPL.}

@item{@racket[(doc id #:from module-path)] --- Looks up @racket[id] as
provided by @racket[module-path]. Use this when the identifier comes from
a specific library, e.g. @racket[(doc second #:from racket/list)].}

@item{@racket[(doc str)] --- When given a string literal, searches the
documentation index. (Not yet implemented.)}

]

The output includes:

@itemlist[
@item{The identifier name and providing module}
@item{The kind (procedure, syntax, value, struct, etc.)}
@item{The full signature from the blue box}
@item{The prose description from the HTML documentation}
]

Output uses ANSI formatting (bold, color) when the terminal supports it,
and falls back to plain text when @tt{TERM} is @tt{dumb} or unset.
}

@defproc[(do-doc [sym symbol?]
                 [mod (or/c #f module-path?)])
         void?]{

The runtime function underlying @racket[doc]. Looks up @racket[sym] in
@racket[mod] (defaulting to @racket['racket] when @racket[mod] is
@racket[#f]) and prints the documentation to @racket[current-output-port].

If the identifier is not found, prints a ``not found'' message.
}

@section{Environment}

@itemlist[

@item{@tt{TERM} --- When set to @tt{dumb} or unset, ANSI colors are
disabled. Any other value enables color output.}

@item{@tt{COLUMNS} --- Sets the terminal width for word wrapping.
Defaults to 80 if unset.}

]
