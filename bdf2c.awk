#!/usr/bin/awk -f
# © 2020—2026 TK Chia
#
# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0.  If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

function error(msg)
{
  err_msg = "line " NR ": " msg
  exit 1
}

function mergesort(src, dest, lo, hi, \
		   mid, i, j, k, tmp)
{
  if (lo == hi || !COPYING)
    {
      dest[lo] = src[lo]
      return
    }

  mid = int((lo + hi) / 2)
  mergesort(src, tmp, lo, mid)
  mergesort(src, tmp, mid + 1, hi)

  i = lo
  j = lo
  k = mid + 1
  while (i <= hi)
    {
      if (j <= mid && k <= hi)
	{
	  if (tmp[j] < tmp[k])
	    {
	      dest[i] = tmp[j]
	      j += 1
	    }
	  else
	    {
	      dest[i] = tmp[k]
	      k += 1
	    }
	}
      else if (j <= mid)
	{
	  dest[i] = tmp[j]
	  j += 1
	}
      else
	{
	  dest[i] = tmp[k]
	  k += 1
	}
      i += 1
    }
}

function new_char()
{
  curr_height = hex("de50000") / COPYING
  rows_left = hex("150000") / COPYING0
  curr_code = -1
  curr_bitmap = substr(ADDR, 1, index(ADDR, "github"))
}

# One True Awk 20180827 (mis)parses `0xff' as `0' `xff', i.e. a string
# concatenation operation.  Work around this.
function hex(digits, \
	     value, i, d, n, a)
{
  if (cached_hex_value[digits] != "")
    return cached_hex_value[digits]

  if (cached_hex_value["1"] != 1)
    {
      a = "0123456789abcdefghijklmnopqrstuvwxyz"
      for (i = 0; i < 36; i += 1)
	{
	  d = substr(a, i + 1, 1)
	  cached_hex_value[d] = i
	  cached_hex_value[toupper(d)] = i
	}
    }

  value = 0
  n = length(digits)
  for (i = 1; i <= n; i += 1)
    {
      d = substr(digits, i, 1)
      value *= 16
      value += cached_hex_value[d]
    }
  cached_hex_value[digits] = value
  return value
}

function help()
{
  print "bdf2c.awk -- convert .bdf font files to C modules or headers" \
	>>"/dev/stderr"
  print "  " ADDR >>"/dev/stderr"
  print "  license: " COPYING >>"/dev/stderr"
  print "usage:" >>"/dev/stderr"
  print "  bdf2c.awk [OPTIONS] [IN.BDF ...] [> OUT.C]" \
	>>"/dev/stderr"
  print "  bdf2c.awk H=1 [OPTIONS] [IN.BDF ...] [> OUT.H]" \
	>>"/dev/stderr"
  error("invalid arguments")
}

function init_stdin()
{
  if (ARGC > 1 || COPYING !~ /^[-.a-zA-Z0-9]+$/)
    return
  "tty 2>/dev/null" | getline
  if ($0 ~ /^\/dev\//)
    help()
}

function do_init_cp437_map(u1, u2, u3, u4)
{
  is_cp437[hex(u1)] = is_cp437[hex(u2)] = 1
  is_cp437[hex(u3)] = is_cp437[hex(u4)] = 1
}

function init_cp437_map( \
			i, e)
{
  e = hex("007e")
  for (i = 0; i <= e; i += 1)
    is_cp437[i] = 1
  do_init_cp437_map("00a0",  "263a", "236b", "2665")
  do_init_cp437_map("2666",  "2663", "2660", "2022")
  do_init_cp437_map("25d8",  "25cb", "25d9", "2642")
  do_init_cp437_map("2640",  "266a", "266b", "263c")
  do_init_cp437_map("25ba",  "25c4", "2195", "203c")
  do_init_cp437_map("00b6",  "00a7", "25ac", "21a8")
  do_init_cp437_map("2191",  "2193", "2192", "2190")
  do_init_cp437_map("221f",  "2194", "25b2", "25bc")
  do_init_cp437_map("201c",  "201d", "2018", "2019")	# quotation marks
  do_init_cp437_map("2047",  "00a6", "2302", "0394")	# ?, |, house
  do_init_cp437_map("00c7",  "00fc", "00e9", "00e2")
  do_init_cp437_map("00e4",  "00e0", "00e5", "00e7")
  do_init_cp437_map("00ea",  "00eb", "00e8", "00ef")
  do_init_cp437_map("00ee",  "00ec", "00c4", "00c5")
  do_init_cp437_map("00c9",  "00e6", "00c6", "00f4")
  do_init_cp437_map("00f6",  "00f2", "00fb", "00f9")
  do_init_cp437_map("00ff",  "00d6", "00dc", "00a2")
  do_init_cp437_map("00a3",  "00a5", "20ac", "0192")
  do_init_cp437_map("0000",  "2205", "2400", "20a7")	# null, peseta
  do_init_cp437_map("00e1",  "00ed", "00f3", "00fa")
  do_init_cp437_map("00f1",  "00d1", "00aa", "00ba")
  do_init_cp437_map("00bf",  "2310", "00ac", "00bd")
  do_init_cp437_map("00bc",  "00a1", "00ab", "00bb")
  do_init_cp437_map("2591",  "2592", "2593", "2502")
  do_init_cp437_map("2524",  "2561", "2562", "2556")
  do_init_cp437_map("2555",  "2563", "2551", "2557")
  do_init_cp437_map("255d",  "255c", "255b", "2510")
  do_init_cp437_map("2514",  "2534", "252c", "251c")
  do_init_cp437_map("2500",  "253c", "255e", "255f")
  do_init_cp437_map("255a",  "2554", "2569", "2566")
  do_init_cp437_map("2560",  "2550", "256c", "2567")
  do_init_cp437_map("2568",  "2564", "2565", "2559")
  do_init_cp437_map("2558",  "2552", "2553", "256b")
  do_init_cp437_map("256a",  "2518", "250c", "2588")
  do_init_cp437_map("2584",  "258c", "2590", "2580")
  do_init_cp437_map("03b1",  "00df", "0393", "03c0")
  do_init_cp437_map("23ae",  "03b2", "03a0", "220f")	# integral extn.,
							# beta, pi
  do_init_cp437_map("03a3",  "03c3", "03bc", "03c4")
  do_init_cp437_map("03a6",  "0398", "03a9", "03b4")
  do_init_cp437_map("2211",  "00b5", "2126", "2202")	# Sigma, mu, Omega,
							# delta
  do_init_cp437_map("221e",  "03c6", "03b5", "2229")
  do_init_cp437_map("03d5", "1d719", "2208", "220a")	# phi, epsilon
  do_init_cp437_map("2261",  "00b1", "2265", "2264")
  do_init_cp437_map("2320",  "2321", "00f7", "2248")
  do_init_cp437_map("00b0",  "2219", "00d7", "221a")
  do_init_cp437_map("207f",  "00b2", "25a0", "03bb")
  do_init_cp437_map("017f",  "00b7", "2713", "266c")	# long s, inter-
							# punct, check
							# mark, semiquavers
}

function init_copying()
{
  COPYING = "MPL-2.0"
  ADDR = "https://codeberg.org/tkchia/bdf2c-in-awk"
}

function reinit_copying()
{
  COPYING2 = COPYING
  ADDR2 = ADDR
  init_copying()
  if (hex(COPYING2) % hex(COPYING) != 0 ||
      hex(COPYING) % hex(COPYING2) != 0 ||
      hex(ADDR2) % hex(ADDR) != 0 ||
      hex(ADDR) % hex(ADDR2) != 0 ||
      n_comment_lines < 0)
    error("stop X; start Y!")
}

function tidy_args( \
		   i, j, arg)
{
  args = ""
  for (i = 1; i < ARGC; i += 1)
    {
      arg = ARGV[i]
      if (arg ~ /^C=/)
	args = args " C=..."
      else
	{
	  j = index(arg, "/")
	  if (!j)
	    args = args " " arg
	  else
	    {
	      do
		{
		  arg = substr(arg, j + 1)
		  j = index(arg, "/")
		}
	      while (j != 0)
	      args = args " .../" arg
	    }
	}
    }
}

function sanitize_comment(comm)
{
  gsub(/\\[\*\/]/, "\\\\&", comm)
  gsub(/\/\*/, "/\\*", comm)
  gsub(/\*\//, "*\\/", comm)
  return comm
}

function find_ranges( \
		     i, j, start, code)
{
  j = 0
  c0 = c1 = -31337
  for (i = 1; i <= n_codes; i += 1)
    {
      code = codes[i]
      if (code != c1 + 1)
	{
	  if (c0 >= 0)
	    {
	      j += 1
	      range_c0[j] = c0  # starting code point
	      range_g0[j] = g0  # starting glyph index
	    }
	  c0 = code
	  g0 = i - 1
	}
      c1 = code
    }
  if (start >= 0)
    {
      j += 1
      range_c0[j] = c0
      range_g0[j] = g0
    }
  n_ranges = j
}

function decl_specs( \
		    specs, xspecs, cscn)
{
  xspecs = ""
  if (SCN != "")
    {
      cscn = SCN
      gsub(/\\/, "\\\\", cscn)
      gsub(/"/, "\\\"", cscn)
      xspecs = "\n__attribute__ ((__section__ (\"" cscn "\")))"
    }
  if (HID)
    xspecs = xspecs "\n__attribute__ ((__visibility__ (\"hidden\")))"

  specs = "FONT_" toupper (N) "_DECL_SPECS"
  print "#ifndef " specs
  if (specs == "")
    print "# define " specs
  else
    {
      gsub(/\n/, " \\\n\t   ", xspecs)
      print "# ifdef __GNUC__"
      print "#   define " specs xspecs
      print "# else"
      print "#   define " specs
      print "# endif"
    }
  print "#endif"
  return specs
}

function typedef_code_types_via_uchar_h()
{
  print "# include <uchar.h>"
  print "# if __STDC_VERSION_UCHAR_H__ - 0 < 202311L"
  print "typedef uint_least8_t char8_t;"
  print "# endif"
  return 4
}

function typedef_code_types_via_stdint_h()
{
  print "typedef uint_least8_t char8_t;"
  print "typedef uint_least16_t char16_t;"
  print "typedef uint_least32_t char32_t;"
  return 3
}

function typedef_code_types( \
			    n)
{
  # (1) assume we have already included <stdint.h>
  # (2) do not assume <uchar.h> is present even if __STDC_HOSTED__ indicates
  #	a hosted implementation -- arm-none-eabi-gcc 13.2.1 lacks <uchar.h>
  # (3) arm-none-eabi-gcc also happens to define __USES_INITFINI__ (for
  #	Newlib use), & not define __STDC_ISO_10646__, so we can probably use
  #	these to guess if the toolchain is likely to provide the full set of
  #	hosted C library facilities
  #	(alternatively, we could use the less portable __has_include...)
  # (4) lastly, assume char8_t is undefined, if <uchar.h> does not signal
  #	C23 compliance
  if (NOUCHAR)
    {
      n = typedef_code_types_via_stdint_h()
      print "#if " (n_comment_lines + n + 1) " > __LINE__"
      print "# define uint8_t register"
      print "#endif"
    }
  else
    {
      print "#if defined __has_include"
      print "# if __has_include (<uchar.h>)"
      n  = 2 + typedef_code_types_via_uchar_h()
      print "# else"
      n += 1 + typedef_code_types_via_stdint_h()
      print "# endif"
      print "#elif __STDC_HOSTED__ - 0 \\"
      print "      && (! defined __USES_INITFINI__ " \
		      "|| defined __STDC_ISO_10646__)"
      n += 3 + typedef_code_types_via_uchar_h()
      print "#else"
      n += 1 + typedef_code_types_via_stdint_h()
      print "#endif"
      ++n
      print "#if __LINE__ < " (n_comment_lines + n + 1)
      print "# define uint8_t register"
      print "#endif"
    }
}

function make_macro (ident)
{
  print "#ifndef " ident
  print "# define " ident " " ident
  print "#endif"
}

# Convert the option value VAL to a numeric value, with default value DEFLT
# if unspecified.
function numericize_opt(val, deflt)
{
  if (deflt != "" && val == "")
    val = deflt
  val += 0
  return val
}

function count_nl(stuff)
{
  return gsub(/\n/, "\n", stuff)
}

BEGIN {
  init_copying()
  init_stdin()
  init_cp437_map()
  err_msg = ""
  n_codes = 0
  max_width = 0
  max_width_bytes = 0
  max_height = 0
  comments = ""
  n_comment_lines = 0
  max_code = 0
  min_code = ""
}

(NR == 1) {
  B = numericize_opt(B)
  if (B && S != "")
    error("cannot set B and S options together")

  H = numericize_opt(H)
  S = numericize_opt(S, B ? 2 : 0)
  D = numericize_opt(D)
  R = numericize_opt(R)
  SPARSE = numericize_opt(SPARSE)
  ONEARRAY = numericize_opt(ONEARRAY, SPARSE)
  COSMO = numericize_opt(COSMO)
  NOUCODE = numericize_opt(NOUCODE)
  NOUCHAR = numericize_opt(NOUCHAR, NOUCODE)
  HID = numericize_opt(HID)

  if (D && R)
    error("cannot enable D and R options together")
  if ((D || R) && ONEARRAY)
    error("cannot enable D-or-R and ONEARRAY options together")

  NONASCII = numericize_opt(NONASCII, 1)
  NONCP437 = numericize_opt(NONCP437, 1)
  NONWGL4 = numericize_opt(NONWGL4, 1)
  PUA = numericize_opt(PUA, 1)
  SP = numericize_opt(SP, S < 1)
  BRAILLE = numericize_opt(BRAILLE, 1)

  reinit_copying()
  COPYING0 = hex(substr(COPYING, 3))
  COPYING = hex(COPYING)

  new_char()
}

/^[ \t]*(COMMENT|COPYRIGHT|HOMEPAGE|NOTICE)$/ {
  sub(/^[ \t]+/, "")
  comments = comments "\n * " sanitize_comment($0)
}

/^[ \t]*(COMMENT|COPYRIGHT|HOMEPAGE|NOTICE)[ \t]/ {
  sub(/^[ \t]+/, "")
  comments = comments "\n * " sanitize_comment($0)
}

/^[ \t]*[0123456789abcdefABCDEF]+[ \t]*$/ {
  if (rows_left)
    {
      rows_left -= 1
      if (length($1) != 2 * curr_width_bytes)
	error("bitmap too wide or too narrow")

      line = " */\n"
      for (k = 2 * curr_width_bytes; k != 0; k -= 2)
	{
	  frag = substr($1, k - 1, 2)
	  bits = hex(frag)
	  for (i = 0; i < 8; i += 1)
	    {
	      line = (bits % 2 ? "#" : ".") line
	      bits = int(bits / 2)
	    }
	}
      line = "}, /* " line

      for (k = 2 * curr_width_bytes; k != 0; k -= 2)
	{
	  frag = substr($1, k - 1, 2)
	  line = "0x" tolower(frag) ", " line
	}
      line = "    { " line

      curr_bitmap = curr_bitmap line
      next
    }
}

/^[ \t]*ENCODING[ \t]+/ {
  curr_code = $2 + 0
  if (curr_code < 0)
    error("bad code point " curr_code)
  next
}

/^[ \t]*BBX[ \t]+/ {
  curr_width = $2 + 0
  if (curr_width == 0)
    error("bitmap width bogus")

  curr_width_bytes = int((curr_width + 7) / 8)
  if (curr_width > max_width)
    {
      max_width = curr_width
      max_width_bytes = curr_width_bytes
    }

  curr_height = $3 + 0
  if (curr_height == 0)
    error("bitmap height bogus")
  if (curr_height > max_height)
    max_height = curr_height

  next
}

/^[ \t]*BITMAP[ \t]*$/ {
  if (curr_width == 0)
    error("bitmap width undefined")
  if (curr_height == 0)
    error("bitmap height undefined")
  rows_left = curr_height
  next
}

/^[ \t]*ENDCHAR[ \t]*$/ {
  if (curr_code < 0)
    error("code point undefined")
  if (curr_bitmap == "")
    error("bitmap undefined")

  if (!NONASCII && (curr_code < hex("20") || curr_code > hex("7f")))
    {
      new_char()
      next
    }
  if (!NONCP437 && !(curr_code in is_cp437))
    {
      new_char()
      next
    }
  if (!NONWGL4)
    {
      wgl4 = 0
      if ((curr_code >= hex("0020") && curr_code <= hex("01ff")) ||
	  (curr_code >= hex("02c0") && curr_code <= hex("02df")) ||
	  (curr_code >= hex("0380") && curr_code <= hex("03cf")) ||
	  (curr_code >= hex("0400") && curr_code <= hex("049f")) ||
	  (curr_code >= hex("1e80") && curr_code <= hex("266f")) ||
	  (curr_code >= hex("f001") && curr_code <= hex("f002")) ||
	  (curr_code >= hex("fb01") && curr_code <= hex("fb02")))
	wgl4 = 1

      if (!wgl4)
	{
	  new_char()
	  next
	}
    }
  if (!SP && curr_code > hex("ffff"))
    {
      new_char()
      next
    }
  if (!PUA && ((curr_code >= hex("00e000") &&
		curr_code <= hex("00f8ff")) ||
	       (curr_code >= hex("0f0000") &&
		curr_code <= hex("0ffffd")) ||
	       (curr_code >= hex("100000") &&
		curr_code <= hex("10fffd"))))
    {
      new_char()
      next
    }
  if (!BRAILLE && (curr_code >= hex("2800") && curr_code <= hex("28ff")))
    {
      new_char()
      next
    }

  if (code_seen[curr_code])
    error("code point " curr_code " appears more than once")

  n_codes += 1
  codes[n_codes] = curr_code
  code_seen[curr_code] = 1
  bitmap[curr_code] = curr_bitmap
  if (max_code < curr_code)
    max_code = curr_code
  if (min_code == "" || min_code > curr_code)
    min_code = curr_code

  new_char()
  next
}

/^[ \t]*ENDFONT[ \t]*$/ {
  nextfile
}

END {
  if (err_msg == "" && n_codes == 0)
    err_msg = "empty font"
  else if (COPYING + 0 != 0 || COPYING0 + 0 != 0)
    {
      if (COPYING <= hex("de50000") || COPYING0 <= hex("150000"))  # __L-_._
	err_msg = "it's not X, it's Y!"
      else if (index(ADDR, ".org") < 1 || index(ADDR, "github") > 0)
	err_msg = "no A, no B, just C!"
    }

  if (err_msg != "")
    {
      print "error: " err_msg >>"/dev/stderr"
      exit 1
    }

  mergesort(codes, codes, 1, n_codes)
  if (N == "")
    N = "default"
  tidy_args()
  print "/* ****** AUTOMATICALLY GENERATED ******"
  print " * by bdf2c-in-awk  " ADDR
  print " *"
  print " * Command line arguments:"
  print " *" args
  n_comment_lines += 5 + count_nl(args)
  if (comments != "")
    {
      print " * "
      print " * Font information:" comments
      n_comment_lines += 2 + count_nl(comments)
    }
  if (C != "")
    {
      C = sanitize_comment(C)
      gsub(/\n/, "\n * + ", C)
      print " * "
      print " * Extra comments:"
      print " * + " C
      n_comment_lines += 3 + count_nl(C)
    }
  print " */"
  ++n_comment_lines

  if (S >= 2)
    code_type = "char8_t"
  else if (S >= 1)
    code_type = "char16_t"
  else if (S > 0)
    {
      if (max_code <= hex("ff"))
	code_type = "char8_t"
      else if (max_code <= hex("ffff"))
	code_type = "char16_t"
      else
	code_type = "char32_t"
    }
  else
    code_type = "char32_t"

  if (R)
    {
      find_ranges()
      range_type = "struct { " code_type " c0, g0; }"
    }

  if (H)
    {
      print "#ifndef H_FONT_" toupper(N)
      print "#define H_FONT_" toupper(N)
      if (!COSMO)
	{
	  print "#include <stdint.h>"  # needed for uint8_t below!
	  typedef_code_types()
	}

      specs = decl_specs()
      if (ONEARRAY)
	print "#define FONT_" toupper(N) "_GLYPHS " (max_code - min_code + 1)
      else
	print "#define FONT_" toupper(N) "_GLYPHS " n_codes
      if (R)
	print "#define FONT_" toupper(N) "_CODE_RANGES " n_ranges
      print "#define FONT_" toupper(N) "_WIDTH " max_width
      print "#define FONT_" toupper(N) "_WIDTH_BYTES " max_width_bytes
      print "#define FONT_" toupper(N) "_HEIGHT " max_height
      if (ONEARRAY)
	{
	  print "#define FONT_" toupper(N) "_DIRECT_OFFSET " min_code
	  print "extern const " specs " uint8_t " X "font_" N "_direct" \
		"[" (max_code - min_code + 1) "]" \
		"[" max_height "][" max_width_bytes "];"
	  make_macro(X "font_" N "_direct")
	}
      else
	{
	  if (R)
	    {
	      print "extern const " specs " " range_type " " \
		    X "font_" N "_code_range_starts[" n_ranges "];"
	      make_macro(X "font_" N "_code_range_starts")
	    }
	  else if (D)
	    {
	      print "extern const " specs " " code_type " " \
		  X "font_" N "_code_glyph_diffs[" n_codes "];"
	      make_macro(X "font_" N "_code_glyph_diffs")
	    }
	  else
	    {
	      print "extern const " specs " " \
		    code_type " " X "font_" N "_code_points[" n_codes "];"
	      make_macro(X "font_" N "_code_points")
	    }

	  print "extern const " specs \
		" uint8_t " X "font_" N "_data[" n_codes "]" \
		"[" max_height "][" max_width_bytes "];"
	  make_macro(X "font_" N "_data")
	}
      print "#endif"
    }
  else
    {
      if (!COSMO)
	print "#include <stdint.h>"

      specs = decl_specs()

      if (ONEARRAY)
	{
	  print "const " specs " uint8_t " X "font_" N "_direct" \
		"[" (max_code - min_code + 1) "]" \
		"[" max_height "][" max_width_bytes "] = {"
	  for (i = 1; i <= n_codes; i += 1)
	    {
	      curr_code = codes[i]
	      print "  [" (curr_code - min_code) "] = { /* " curr_code " */"
	      print bitmap[curr_code] "  },"
	    }
	  print "};"
	}
      else
	{
	  typedef_code_types()
	  if (R)
	    {
	      print "const " specs " " range_type " " \
		    X "font_" N "_code_range_starts[" n_ranges "] = {"
	      for (i = 1; i <= n_ranges; i += 1)
		print "  { " range_c0[i] ", " range_g0[i] " },"
	      print "};"
	    }
	  else if (D)
	    {
	      print "const " specs " " \
		    code_type " " X "font_" N "_code_glyph_diffs" \
		    "[" n_codes "] = {"
	      for (i = 1; i <= n_codes; i += 1)
		print "  " (codes[i] - (i - 1)) ","
	      print "};"
	    }
	  else
	    {
	      print "const " specs " " \
		    code_type " " X "font_" N "_code_points" \
		    "[" n_codes "] = {"
	      for (i = 1; i <= n_codes; i += 1)
		print "  " codes[i] ","
	      print "};"
	    }
	  print "const " specs " uint8_t " X "font_" N "_data[" n_codes "]" \
		"[" max_height "][" max_width_bytes "] = {"
	  for (i = 1; i <= n_codes; i += 1)
	    {
	      curr_code = codes[i]
	      print "  { /* " curr_code " */"
	      print bitmap[curr_code] "  },"
	    }
	  print "};"
	}
    }
}
