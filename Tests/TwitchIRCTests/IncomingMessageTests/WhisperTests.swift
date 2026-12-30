import XCTest

@testable import TwitchIRC

final class WhisperTests: XCTestCase {

  func testParsedValues1() throws {
    let string =
      "@badges=;color=;display-name=drizzlepickles;emotes=;message-id=1;thread-id=684111155_699948886;turbo=0;user-id=699948886;user-type= :drizzlepickles!drizzlepickles@drizzlepickles.tmi.twitch.tv WHISPER royalealchemist :hello sir"

    let whisper: Whisper = try TestUtils.parseAndUnwrap(string: string)

    XCTAssertEqual(whisper.receiver, "royalealchemist")
    XCTAssertEqual(whisper.message, "hello sir")
    XCTAssertEqual(whisper.badges, [])
    XCTAssertNil(whisper.color)
    XCTAssertEqual(whisper.displayName, "drizzlepickles")
    XCTAssertEqual(whisper.userLogin, "drizzlepickles")
    XCTAssertEqual(whisper.emotes, [])
    XCTAssertEqual(whisper.messageID, "1")
    XCTAssertEqual(whisper.threadID, "684111155_699948886")
    XCTAssertEqual(whisper.userID, "699948886")
    XCTAssertTrue(
      whisper.parsingLeftovers.isEmpty, "Non-empty parsing left-overs: \(whisper.parsingLeftovers)")
  }

  func testParsedValues2() throws {
    let string =
      "@badges=;color=#1E90FF;display-name=MahdiMMBM;emotes=30259:0-6,8-14;message-id=3;thread-id=519827148_684111155;turbo=0;user-id=519827148;user-type= :mahdimmbm!mahdimmbm@mahdimmbm.tmi.twitch.tv WHISPER royalealchemist :HeyGuys HeyGuys"

    let whisper: Whisper = try TestUtils.parseAndUnwrap(string: string)

    XCTAssertEqual(whisper.receiver, "royalealchemist")
    XCTAssertEqual(whisper.message, "HeyGuys HeyGuys")
    XCTAssertEqual(whisper.badges, [])
    XCTAssertEqual(whisper.color, "#1E90FF")
    XCTAssertEqual(whisper.displayName, "MahdiMMBM")
    XCTAssertEqual(whisper.userLogin, "mahdimmbm")
    XCTAssertEqual(whisper.emotes, expectedEmotes("30259:0-6,8-14", in: whisper.message))
    XCTAssertEqual(whisper.messageID, "3")
    XCTAssertEqual(whisper.threadID, "519827148_684111155")
    XCTAssertEqual(whisper.userID, "519827148")
    XCTAssertTrue(
      whisper.parsingLeftovers.isEmpty, "Non-empty parsing left-overs: \(whisper.parsingLeftovers)")
  }

  func testLocalizedDisplayNameAndReorderedTagsWithoutUserType() throws {
    let string =
      "@thread-id=434919515_684111155;badges=staff/1;color=#FF69B4;display-name=건조한갱생거북;message-id=42;emotes=30259:0-6;user-id=434919515 :newturtle_timi!newturtle_timi@newturtle_timi.tmi.twitch.tv WHISPER royalealchemist :HeyGuys 안녕"

    let whisper: Whisper = try TestUtils.parseAndUnwrap(string: string)

    XCTAssertEqual(whisper.receiver, "royalealchemist")
    XCTAssertEqual(whisper.message, "HeyGuys 안녕")
    XCTAssertEqual(whisper.badges, [Badge(setID: "staff", version: "1")])
    XCTAssertEqual(whisper.color, "#FF69B4")
    XCTAssertEqual(whisper.displayName, "건조한갱생거북")
    XCTAssertEqual(whisper.userLogin, "newturtle_timi")
    XCTAssertEqual(whisper.emotes, expectedEmotes("30259:0-6", in: whisper.message))
    XCTAssertEqual(whisper.messageID, "42")
    XCTAssertEqual(whisper.threadID, "434919515_684111155")
    XCTAssertEqual(whisper.userID, "434919515")
    XCTAssertTrue(
      whisper.parsingLeftovers.isEmpty, "Non-empty parsing left-overs: \(whisper.parsingLeftovers)")
  }

  func testEmotesAsFinalTagAndOmittedOptionalTags() throws {
    let string =
      "@user-id=519827148;badges=;display-name=MahdiMMBM;emotes=30259:0-6 :mahdimmbm!mahdimmbm@mahdimmbm.tmi.twitch.tv WHISPER royalealchemist :HeyGuys"

    let whisper: Whisper = try TestUtils.parseAndUnwrap(string: string)

    XCTAssertEqual(whisper.userLogin, "mahdimmbm")
    XCTAssertEqual(whisper.displayName, "MahdiMMBM")
    XCTAssertEqual(whisper.userID, "519827148")
    XCTAssertNil(whisper.color)
    XCTAssertNil(whisper.messageID)
    XCTAssertNil(whisper.threadID)
    XCTAssertEqual(whisper.emotes, expectedEmotes("30259:0-6", in: whisper.message))
    XCTAssertTrue(
      whisper.parsingLeftovers.isEmpty, "Non-empty parsing left-overs: \(whisper.parsingLeftovers)")
  }

  func testMessageColonHandlingEdgeCases() throws {
    let cases: [(payload: String, expectedMessage: String)] = [
      (":ّ", "ّ"),
      ("hello", "hello"),
      (":", ""),
      ("::)", ":)"),
    ]

    for testCase in cases {
      let string =
        "@badges=;display-name=alice;emotes=;user-id=1 :alice!alice@alice.tmi.twitch.tv WHISPER bob \(testCase.payload)"
      let whisper: Whisper = try TestUtils.parseAndUnwrap(string: string)
      XCTAssertEqual(whisper.receiver, "bob", testCase.payload)
      XCTAssertEqual(whisper.userLogin, "alice", testCase.payload)
      XCTAssertEqual(whisper.message, testCase.expectedMessage, testCase.payload)
      XCTAssertTrue(
        whisper.parsingLeftovers.isEmpty,
        "Non-empty parsing left-overs for \(testCase.payload): \(whisper.parsingLeftovers)")
    }
  }

  func testMalformedSenderPrefixesAndPayloadsAreRejected() throws {
    let malformedLines = [
      "@badges=;display-name=alice;emotes=;user-id=1 WHISPER bob :hello",
      "@badges=;display-name=alice;emotes=;user-id=1 :tmi.twitch.tv WHISPER bob :hello",
      "@badges=;display-name=alice;emotes=;user-id=1 :alice!alice.tmi.twitch.tv WHISPER bob :hello",
      "@badges=;display-name=alice;emotes=;user-id=1 :alice@alice.tmi.twitch.tv WHISPER bob :hello",
      "@badges=;display-name=alice;emotes=;user-id=1 :alice!bob@alice.tmi.twitch.tv WHISPER bob :hello",
      "@badges=;display-name=alice;emotes=;user-id=1 :alice!alice@bob.tmi.twitch.tv WHISPER bob :hello",
      "@badges=;display-name=alice;emotes=;user-id=1 :!@.tmi.twitch.tv WHISPER bob :hello",
      "@badges=;display-name=alice;emotes=;user-id=1 :alice!alice@alice. WHISPER bob :hello",
      "@badges=;display-name=alice;emotes=;user-id=1 :alice!alice@alicetmi.twitch.tv WHISPER bob :hello",
      "@badges=;display-name=alice;emotes=;user-id=1 :alice!alice@alice.example.com WHISPER bob :hello",
      "@badges=;display-name=alice;emotes=;user-id=1 :alice!alice@aliceX WHISPER bob :hello",
      ":alice!alice@alice.tmi.twitch.tv WHISPER bob :hello",
      "@badges=;display-name=alice;emotes=;user-id=1 :alice!alice@alice.tmi.twitch.tv WHISPER :hello world",
      "@badges=;display-name=alice;emotes=;user-id=1 :alice!alice@alice.tmi.twitch.tv WHISPER bob",
    ]

    for line in malformedLines {
      let result = try XCTUnwrap(IncomingMessage.parse(ircOutput: line).first, line)
      guard case .malformed = result.outcome else {
        XCTFail("Expected malformed outcome for: \(line), got \(result.outcome)")
        continue
      }
      XCTAssertNil(result.message, line)
    }
  }

  func testInitializerSourceCompatibility() {
    let minimal = Whisper(
      receiver: "royalealchemist",
      message: "hello",
      userID: "699948886"
    )
    XCTAssertEqual(minimal.userLogin, "")

    let fullWithoutUserLogin = Whisper(
      receiver: "royalealchemist",
      message: "hello",
      badges: [Badge(setID: "staff", version: "1")],
      color: "#1E90FF",
      displayName: "MahdiMMBM",
      emotes: [],
      messageID: "3",
      threadID: "519827148_684111155",
      userID: "519827148",
      parsingLeftovers: ParsingLeftovers()
    )
    XCTAssertEqual(fullWithoutUserLogin.displayName, "MahdiMMBM")
    XCTAssertEqual(fullWithoutUserLogin.userLogin, "")

    let withUserLogin = Whisper(
      receiver: "royalealchemist",
      message: "hello",
      displayName: "건조한갱생거북",
      userLogin: "newturtle_timi",
      userID: "434919515"
    )
    XCTAssertEqual(withUserLogin.displayName, "건조한갱생거북")
    XCTAssertEqual(withUserLogin.userLogin, "newturtle_timi")
  }
}
