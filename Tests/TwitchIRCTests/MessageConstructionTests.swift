import TwitchIRC
import XCTest

// Deliberately import without @testable: these constructors must work for library clients.
final class MessageConstructionTests: XCTestCase {
  func testRequiredNoticeAndHostPayloads() {
    let notice = Notice(kind: .global(message: "Connected"))
    let kind: Notice.Kind = notice.kind
    guard case .global(let text) = kind else { return XCTFail("Expected a global notice") }
    XCTAssertEqual(text, "Connected")

    let host = HostTarget(channel: "channel", action: .start(hostedChannel: "target"))
    let action: HostTarget.Action = host.action
    guard case .start(let channel) = action else { return XCTFail("Expected a host action") }
    XCTAssertEqual(channel, "target")
  }

  func testMinimalPrivateMessageConstruction() {
    let message = PrivateMessage(
      channel: "channel", message: "Hello", userLogin: "viewer",
      id: "message", roomID: "room", userID: "user")
    XCTAssertNil(message.animationID)
    XCTAssertNil(message.replyParent)
    XCTAssertNil(message.replyThreadParent)
    XCTAssertNil(message.pinnedChat)
    XCTAssertNil(message.source)
    XCTAssertNil(message.timestampMilliseconds)

    let animated = PrivateMessage(
      channel: "channel", message: "Hello", userLogin: "viewer",
      messageType: "animated-message", animationID: "cosmic-abyss",
      id: "message", roomID: "room", userID: "user")
    XCTAssertEqual(animated.messageType, "animated-message")
    XCTAssertEqual(animated.animationID, "cosmic-abyss")
  }

  func testPublicUserNoticeConstruction() {
    let notice = UserNotice(
      channel: "channel", id: "message", userLogin: "moderator",
      kind: .modiversary(.init(months: 12)), rawKind: "modiversary",
      roomID: "room", source: .init(id: "source", roomID: "room"), userID: "user")
    let category: UserNotice.Kind = notice.kind
    guard case .modiversary(let anniversary) = category else {
      return XCTFail("Expected a Modiversary payload")
    }
    XCTAssertEqual(anniversary.months, 12)
    XCTAssertEqual(notice.channel, "channel")
  }

  func testPublicWhisperConstruction() {
    let withoutLogin = Whisper(
      receiver: "recipient", message: "Hello", displayName: "Sender", userID: "123")
    XCTAssertEqual(withoutLogin.userLogin, "")

    let withLogin = Whisper(
      receiver: "recipient", message: "Hello", displayName: "Sender", userLogin: "sender",
      userID: "123")
    XCTAssertEqual(withLogin.userLogin, "sender")
  }
}
