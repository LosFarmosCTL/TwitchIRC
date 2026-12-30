@testable import TwitchIRC

func expectedEmotes(_ tag: String, in text: String) -> [Emote] {
  var parser = ParametersParser("emotes=" + tag)
  return parser.emotes(in: text)
}
