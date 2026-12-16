// Package fonts contains the default fonts used by the application.
// These are embedded in the binary using Go's embed package.
// The fonts are Liberation Fonts (SIL Open Font License) patched with the
// Nerd Fonts font-patcher (https://github.com/ryanoasis/nerd-fonts, MIT; see
// LICENSE-NerdFonts) to include Nerd Font icons: Font Awesome, Font Awesome
// Extension, Font Logos, Octicons, Codicons, Power Symbols, Pomicons,
// Powerline and Weather Icons. Sans uses variable-width icons and Mono uses
// single-width icons. The glyph names are kept as "Liberation*" so themes keep
// working.
package fonts

import _ "embed"

// Liberation Sans - SIL Open Font License
// https://github.com/liberationfonts/liberation-fonts

// LiberationSansRegular font
//
//go:embed LiberationSans-Regular.ttf
var LiberationSansRegular []byte

// LiberationSansBold font
//
//go:embed LiberationSans-Bold.ttf
var LiberationSansBold []byte

// LiberationSansItalic font
//
//go:embed LiberationSans-Italic.ttf
var LiberationSansItalic []byte

// LiberationSansBoldItalic font
//
//go:embed LiberationSans-BoldItalic.ttf
var LiberationSansBoldItalic []byte

// Liberation Mono - SIL Open Font License
// https://github.com/liberationfonts/liberation-fonts

// LiberationMonoRegular font
//
//go:embed LiberationMono-Regular.ttf
var LiberationMonoRegular []byte

// LiberationMonoBold font
//
//go:embed LiberationMono-Bold.ttf
var LiberationMonoBold []byte

// LiberationMonoItalic font
//
//go:embed LiberationMono-Italic.ttf
var LiberationMonoItalic []byte

// LiberationMonoBoldItalic font
//
//go:embed LiberationMono-BoldItalic.ttf
var LiberationMonoBoldItalic []byte
