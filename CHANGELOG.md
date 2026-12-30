# Changelog

<!-- Add changes under Unreleased. Move them into a new X.Y.Z section when ready.
Successful CI on main prepares a draft release; publishing remains manual. -->

## Unreleased

- Add `userLogin` to `Whisper`, parsed from the IRC sender prefix, with a
  default value in `Whisper.init` for source compatibility.
- Fix `Whisper` tag parsing so the sender prefix is split cleanly before tag
  decoding regardless of tag order, and preserve message text when no leading
  colon is present.
- Add `animationID` to `PrivateMessage`, parsed from `animation-id` (`nil` when
  absent or empty) for Bits Power-Ups Message Effects.
- Add `Equatable` and `Hashable` conformances across all public value types
  (`IncomingMessage`, `OutgoingMessage`, `PrivateMessage` and its nested types,
  `UserNotice` and its `Kind` / payload types, `MessageParseResult`,
  `RawIRCMessage`, `ParsingLeftovers`, `ParsingDiagnostic`, `SharedChatSource`,
  and the remaining incoming message models).

## 2.2.0

- Add `isFreeTrial` to `UserNotice.Kind.SubInfo` and `ReSubInfo`, parsed from
  `msg-param-is-free-trial` (`false` when absent), including in Shared Chat
  `sub` and `resub` notices.

## 2.1.0

- Accept `msg-param-recipient-name` as a fallback and lowercase `prime` as a
  subscription plan value in `USERNOTICE` parsing.
- Add array overloads for outgoing `JOIN` and `PART` to send multiple channels
  in one command. Empty arrays return `nil`.

## 2.0.0

This release modernizes the public API and expands Twitch IRC compatibility.
It requires Swift 6.4 or later and uses Swift 6 language mode. There are no
package dependencies.

**2.0.0 is a breaking release.** See the [migration guide](https://github.com/LosFarmosCTL/TwitchIRC/blob/2.0.0/MIGRATION-2.0.md)
for before-and-after examples and the complete migration details.

### Breaking changes

- Decode IRCv3 escapes once in typed tag-backed fields and escape outgoing tag
  values during serialization; raw envelopes and leftovers retain their wire values.
- Parsing returns named `MessageParseResult` values with parsed, unsupported, and
  malformed outcomes, raw IRC envelopes, and structured diagnostics.
- Public message construction uses explicit initializers. Parsed properties are
  read-only, and required payload kinds no longer use implicitly unwrapped optionals.
- Missing metadata and nested payloads, including conditional notice metadata,
  are represented by optionals. Partial `ROOMSTATE` updates preserve the distinction
  between absent settings and false/zero.
- Emotes and GIFs are typed collections decoded during parsing. Shared Unicode
  scalar ranges provide safe extraction and conversion to Swift string indices.
- `PrivateMessage.message` exposes normalized `/me` text with an `isAction` flag.
  Media ranges refer to the exposed text; original framing survives in the raw envelope.
- Badges and badge metadata use separate `Badge` and `BadgeInfo` values.
- Public names distinguish message IDs from categories, clarify timestamp units,
  and consistently capitalize embedded acronyms. Field documentation identifies
  the exact IRC tags. See the migration guide's naming table.
- `Emote.isAnimated` is removed because IRC IDs do not reliably describe asset formats.

### Twitch compatibility and fixes

- Expose the optional `target-user-id` tag on notices as `targetUserID`.
- Decode capability acknowledgements and rejections, preserving unknown names.
- Recognize lead moderators in badge-based moderator checks.
- Preserve unknown `USERNOTICE` categories and their common metadata.
- Decode Modiversary notices, including Shared Chat source notices.
- Accept viewer milestone notices without unofficial reward or VIP metadata.
- Expose GIF metadata with its original URL, alongside typed media ranges.
- Reject malformed media ranges without crashing; retain valid entries and report
  diagnostics for invalid ones.

### Adopting this fork

Point SwiftPM at this repository; releases here do not replace upstream releases:

```swift
.package(url: "https://github.com/LosFarmosCTL/TwitchIRC", from: "2.0.0"),
```

The product and import remain `TwitchIRC`.
