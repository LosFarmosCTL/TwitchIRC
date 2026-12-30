import Testing
import TwitchIRC

struct ValueConformanceTests {

  private func expectEqualAndHashMatch<T: Hashable>(_ lhs: T, _ rhs: T) {
    #expect(lhs == rhs)
    #expect(Set([lhs, rhs]).count == 1)
  }

  private func expectNotEqual<T: Hashable>(_ lhs: T, _ rhs: T) {
    #expect(lhs != rhs)
    #expect(Set([lhs, rhs]).count == 2)
  }

  private func samplePrivateMessage(
    replyParent: PrivateMessage.ReplyParent? = nil,
    replyThreadParent: PrivateMessage.ReplyThreadParent? = nil,
    pinnedChat: PrivateMessage.PinnedChat? = nil,
    source: SharedChatSource? = nil,
    leftovers: ParsingLeftovers = ParsingLeftovers()
  ) -> PrivateMessage {
    PrivateMessage(
      channel: "channel",
      message: "Hello world",
      isAction: true,
      badgeInfo: [BadgeInfo(setID: "subscriber", value: "3")],
      badges: [Badge(setID: "subscriber", version: "3")],
      color: "#FF0000",
      displayName: "Viewer",
      userLogin: "viewer",
      id: "msg-1",
      roomID: "room-1",
      source: source,
      sourceOnly: source == nil ? nil : false,
      timestampMilliseconds: 1_700_000_000_000,
      userID: "user-1",
      replyParent: replyParent,
      replyThreadParent: replyThreadParent,
      pinnedChat: pinnedChat,
      parsingLeftovers: leftovers
    )
  }

  @Test
  func privateMessageGraphEqualityAndHashing() {
    let reply = PrivateMessage.ReplyParent(
      displayName: "Parent", userLogin: "parent", message: "Hi", id: "p-1", userID: "u-p")
    let thread = PrivateMessage.ReplyThreadParent(
      userLogin: "starter", messageID: "t-1", displayName: "Starter", userID: "u-t")
    let pinned = PrivateMessage.PinnedChat(
      amount: 500, canonicalAmount: 500, currency: "USD", exponent: 2,
      isSystemMessage: false, level: "TWO")
    let source = SharedChatSource(
      id: "src-1", roomID: "src-room",
      badgeInfo: [BadgeInfo(setID: "subscriber", value: "12")],
      badges: [Badge(setID: "moderator", version: "1")])
    let leftovers = ParsingLeftovers(
      unusedPairs: [ParsingLeftovers.UnusedPair(key: "extra", value: "1")],
      unavailableKeys: ["missing"],
      unparsedKeys: [ParsingLeftovers.UnparsedKey(key: "bad", value: "abc", type: "UInt")])

    let first = samplePrivateMessage(
      replyParent: reply, replyThreadParent: thread, pinnedChat: pinned,
      source: source, leftovers: leftovers)
    let copy = samplePrivateMessage(
      replyParent: reply, replyThreadParent: thread, pinnedChat: pinned,
      source: source, leftovers: leftovers)
    expectEqualAndHashMatch(first, copy)

    let changedReply = PrivateMessage.ReplyParent(
      displayName: "Parent", userLogin: "parent", message: "Other", id: "p-1", userID: "u-p")
    expectNotEqual(
      first,
      samplePrivateMessage(
        replyParent: changedReply, replyThreadParent: thread, pinnedChat: pinned,
        source: source, leftovers: leftovers))
    expectNotEqual(
      thread,
      PrivateMessage.ReplyThreadParent(
        userLogin: "starter", messageID: "t-1", displayName: "Other", userID: "u-t"))
    expectNotEqual(
      pinned,
      PrivateMessage.PinnedChat(
        amount: 500, canonicalAmount: 500, currency: "USD", exponent: 0,
        isSystemMessage: false, level: "TWO"))
    expectNotEqual(source, SharedChatSource(id: "src-1", roomID: "other-room"))
    expectNotEqual(
      leftovers,
      ParsingLeftovers(
        unusedPairs: [ParsingLeftovers.UnusedPair(key: "extra", value: "2")],
        unavailableKeys: ["missing"],
        unparsedKeys: [ParsingLeftovers.UnparsedKey(key: "bad", value: "abc", type: "UInt")]))
  }

  @Test
  func userNoticeAndIndirectSharedChatKindEqualityAndHashing() {
    let sub = UserNotice.Kind.SubInfo(
      cumulativeMonths: 3, subPlan: .tier1, subPlanName: "Tier 1", isFreeTrial: true)
    let source = SharedChatSource(id: "src-1", roomID: "src-room")
    let first = UserNotice(
      channel: "channel", id: "notice-1", userLogin: "viewer",
      kind: .sharedChatNotice(sourceNotice: .sub(sub)), rawKind: "sharedchatnotice",
      roomID: "room-1", source: source, sourceKind: "sub", userID: "user-1")
    let copy = UserNotice(
      channel: "channel", id: "notice-1", userLogin: "viewer",
      kind: .sharedChatNotice(sourceNotice: .sub(sub)), rawKind: "sharedchatnotice",
      roomID: "room-1", source: source, sourceKind: "sub", userID: "user-1")
    let nilSource = UserNotice(
      channel: "channel", id: "notice-1", userLogin: "viewer",
      kind: .sharedChatNotice(sourceNotice: nil), rawKind: "sharedchatnotice",
      roomID: "room-1", source: source, sourceKind: "future_notice", userID: "user-1")

    expectEqualAndHashMatch(first, copy)
    expectNotEqual(first, nilSource)
    expectEqualAndHashMatch(IncomingMessage.userNotice(first), IncomingMessage.userNotice(copy))
    expectNotEqual(IncomingMessage.userNotice(first), IncomingMessage.userNotice(nilSource))
  }

  @Test
  func moderationAndStateModelsEqualityAndHashing() {
    expectEqualAndHashMatch(
      ClearChat(channel: "ch", userLogin: "viewer", banDuration: 60),
      ClearChat(channel: "ch", userLogin: "viewer", banDuration: 60))
    expectNotEqual(
      ClearChat(channel: "ch", userLogin: "viewer", banDuration: 60),
      ClearChat(channel: "ch", userLogin: "viewer", banDuration: nil))
    expectEqualAndHashMatch(
      ClearMessage(
        channel: "ch", message: "bye", userLogin: "viewer", targetMessageID: "id-1", roomID: "r1"),
      ClearMessage(
        channel: "ch", message: "bye", userLogin: "viewer", targetMessageID: "id-1", roomID: "r1"))
    expectEqualAndHashMatch(
      RoomState(channel: "ch", emoteOnly: true, followersOnly: 10, roomID: "r1"),
      RoomState(channel: "ch", emoteOnly: true, followersOnly: 10, roomID: "r1"))
    expectNotEqual(
      RoomState(channel: "ch", emoteOnly: true, roomID: "r1"),
      RoomState(channel: "ch", emoteOnly: nil, roomID: "r1"))
    expectEqualAndHashMatch(
      UserState(channel: "ch", displayName: "Viewer", id: "id-1"),
      UserState(channel: "ch", displayName: "Viewer", id: "id-1"))
    expectEqualAndHashMatch(
      GlobalUserState(displayName: "Viewer", userID: "u1"),
      GlobalUserState(displayName: "Viewer", userID: "u1"))
    expectEqualAndHashMatch(
      Notice(kind: .local(channel: "ch", message: "Slow", code: .slowOn), rawCode: "slow_on"),
      Notice(kind: .local(channel: "ch", message: "Slow", code: .slowOn), rawCode: "slow_on"))
    expectNotEqual(
      Notice(kind: .local(channel: "ch", message: "Slow", code: .slowOn), rawCode: "slow_on"),
      Notice(kind: .global(message: "Slow")))
    expectEqualAndHashMatch(
      Whisper(receiver: "bob", message: "hi", userID: "u1"),
      Whisper(receiver: "bob", message: "hi", userID: "u1"))
  }

  @Test
  func connectionAndOutgoingModelsEqualityAndHashing() {
    expectEqualAndHashMatch(
      Capabilities(response: .acknowledged, capabilities: [.tags, .commands]),
      Capabilities(
        response: .acknowledged, rawCapabilities: ["twitch.tv/tags", "twitch.tv/commands"]))
    expectNotEqual(
      Capabilities(response: .acknowledged, capabilities: [.tags]),
      Capabilities(response: .rejected, capabilities: [.tags]))
    expectEqualAndHashMatch(
      ChannelEntrance(message: "End", userLogin: "u", joinedChannel: "ch", number: 366),
      ChannelEntrance(message: "End", userLogin: "u", joinedChannel: "ch", number: 366))
    expectEqualAndHashMatch(
      ConnectionNotice(message: "Welcome", userLogin: "u", number: 1),
      ConnectionNotice(message: "Welcome", userLogin: "u", number: 1))
    expectEqualAndHashMatch(
      HostTarget(channel: "ch", numberOfViewers: 42, action: .start(hostedChannel: "other")),
      HostTarget(channel: "ch", numberOfViewers: 42, action: .start(hostedChannel: "other")))
    expectNotEqual(
      HostTarget(channel: "ch", action: .start(hostedChannel: "other")),
      HostTarget(channel: "ch", action: .stop))
    expectEqualAndHashMatch(
      Join(channel: "ch", userLogin: "u"), Join(channel: "ch", userLogin: "u"))
    expectEqualAndHashMatch(
      Part(channel: "ch", userLogin: "u"), Part(channel: "ch", userLogin: "u"))
    expectEqualAndHashMatch(
      UnknownCommand(username: "u", command: "FOO", message: "Unknown"),
      UnknownCommand(username: "u", command: "FOO", message: "Unknown"))
    expectEqualAndHashMatch(
      OutgoingMessage.privateMessage(to: "ch", message: "hi", clientNonce: "n1"),
      OutgoingMessage.privateMessage(to: "ch", message: "hi", clientNonce: "n1"))
    expectNotEqual(
      OutgoingMessage.capabilities([.tags]), OutgoingMessage.capabilities([.commands]))
  }

  @Test
  func envelopeAndParseResultEqualityAndHashing() throws {
    expectEqualAndHashMatch(
      ParsingDiagnostic.unusedTag(name: "future", value: nil),
      ParsingDiagnostic.unusedTag(name: "future", value: nil))
    expectNotEqual(
      ParsingDiagnostic.unusedTag(name: "future", value: nil),
      ParsingDiagnostic.unusedTag(name: "future", value: ""))

    let rawWithColon = try #require(RawIRCMessage(line: "PING :token"))
    let rawWithoutColon = try #require(RawIRCMessage(line: "PING token"))
    let rawOtherToken = try #require(RawIRCMessage(line: "PING :other"))
    expectEqualAndHashMatch(rawWithColon, rawWithoutColon)
    expectNotEqual(rawWithColon, rawOtherToken)

    let tags =
      "@badge-info=;badges=;color=;display-name=Viewer;emotes=;flags=;id=m1;room-id=r1;user-id=u1"
    let line = "\(tags) :viewer!viewer@viewer.tmi.twitch.tv PRIVMSG #ch :Hello"
    let parsedFirst = try #require(IncomingMessage.parse(ircOutput: line).first)
    let parsedSecond = try #require(IncomingMessage.parse(ircOutput: line).first)
    expectEqualAndHashMatch(parsedFirst, parsedSecond)
  }
}
