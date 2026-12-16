import { defineHexConfig } from "@hex/commands"

// Hex runs this file itself and reloads it when you save. It is plain
// TypeScript or JavaScript with no npm packages: transformations return text.
// fetch and node:child_process are there once you allow them in Hex; see
// https://anoma.ly/hex/docs/transforms

// A word counts as an acronym when it has at least two capital letters and no
// lowercase ones, apart from a plural "s": API, APIs, NASA, MP3, B2B.
// Dotted ones like U.S.A. count too. Everything else is lowercased, "I" included.
const isAcronym = (word: string) =>
  /^[\p{Lu}\p{N}]+s?$/u.test(word) && (word.match(/\p{Lu}/gu) ?? []).length >= 2

const isDottedAcronym = (word: string) => /^(?:\p{Lu}\.)+\p{Lu}?\.?$/u.test(word)

const lowercaseExceptAcronyms = (text: string) =>
  text.replace(/(?:\p{L}\.){2,}|[\p{L}\p{N}]+/gu, (word) =>
    isAcronym(word) || isDottedAcronym(word) ? word : word.toLowerCase(),
  )

export default defineHexConfig({
  // Transformations appear as optional final steps in every dictation mode.
  transformations: {
    "trim-whitespace": {
      name: "Trim whitespace",
      description: "Remove leading and trailing whitespace",
      transform: (text) => text.trim(),
    },
    "lowercase-except-acronyms": {
      name: "Lowercase except acronyms",
      description: "Lowercase every word except acronyms such as API, NASA, or U.S.",
      transform: lowercaseExceptAcronyms,
    },
  },
})
