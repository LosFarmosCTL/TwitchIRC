import XCTest

@testable import TwitchIRC

final class UserNoticeSubscriptionTests: XCTestCase {
  typealias Action = UserNotice.Kind

  func testParsedValues1() throws {
    let string =
      #"@badge-info=;badges=staff/1,broadcaster/1,turbo/1;color=#008000;display-name=ronni;emotes=;id=db25007f-7a18-43eb-9379-80131e44d633;login=ronni;mod=0;msg-id=resub;msg-param-cumulative-months=6;msg-param-streak-months=2;msg-param-should-share-streak=1;msg-param-sub-plan=Prime;msg-param-sub-plan-name=Prime;room-id=1337;subscriber=1;system-msg=ronni\shas\ssubscribed\sfor\s6\smonths!;tmi-sent-ts=1507246572675;turbo=1;user-id=1337;user-type=staff;vip=0 :tmi.twitch.tv USERNOTICE #dallas :Great stream -- keep it up!"#

    let userNotice: UserNotice = try TestUtils.parseAndUnwrap(string: string)

    XCTAssertEqual(userNotice.channel, "dallas")
    XCTAssertEqual(userNotice.message, "Great stream -- keep it up!")
    XCTAssertEqual(userNotice.badgeInfo, [])
    XCTAssertEqual(
      userNotice.badges,
      [
        Badge(setID: "staff", version: "1"), Badge(setID: "broadcaster", version: "1"),
        Badge(setID: "turbo", version: "1"),
      ])
    XCTAssertEqual(userNotice.color, "#008000")
    XCTAssertEqual(userNotice.displayName, "ronni")
    XCTAssertEqual(userNotice.emotes, [])
    XCTAssertEqual(userNotice.flags, [])
    XCTAssertEqual(userNotice.id, "db25007f-7a18-43eb-9379-80131e44d633")
    XCTAssertEqual(userNotice.userLogin, "ronni")
    XCTAssertEqual(userNotice.roomID, "1337")
    XCTAssertEqual(userNotice.systemMessage, "ronni has subscribed for 6 months!")
    XCTAssertEqual(userNotice.timestampMilliseconds, 1_507_246_572_675)
    XCTAssertEqual(userNotice.userID, "1337")
    XCTAssertNil(userNotice.sourceKind)
    XCTAssertNil(userNotice.source)
    XCTAssertTrue(
      userNotice.parsingLeftovers.isEmpty,
      "Non-empty parsing left-overs: \(userNotice.parsingLeftovers)")

    let info: Action.ReSubInfo = try unwrapInnerValue(action: userNotice.kind)

    XCTAssertEqual(info.cumulativeMonths, 6)
    XCTAssertEqual(info.shouldShareStreak, true)
    XCTAssertEqual(info.streakMonths, 2)
    XCTAssertEqual(info.subPlan, .prime)
    XCTAssertEqual(info.subPlanName, "Prime")
    XCTAssertNil(info.anonGift)
    XCTAssertNil(info.months)
    XCTAssertNil(info.multimonthDuration)
    XCTAssertNil(info.multimonthTenure)
    XCTAssertNil(info.wasGifted)
    XCTAssertNil(info.giftMonthBeingRedeemed)
    XCTAssertNil(info.giftMonths)
    XCTAssertNil(info.gifterID)
    XCTAssertNil(info.gifterLogin)
    XCTAssertNil(info.gifterName)
    XCTAssertFalse(info.isFreeTrial)
  }

  func testFreeTrialSub() throws {
    let string =
      #"@badge-info=;badges=;color=;display-name=ronni;emotes=;id=trial-sub;login=ronni;msg-id=sub;msg-param-cumulative-months=1;msg-param-is-free-trial=true;msg-param-should-share-streak=0;msg-param-sub-plan=1000;msg-param-sub-plan-name=Tier1;room-id=1337;system-msg=ronni\ssubscribed;tmi-sent-ts=1507246572675;user-id=1337;vip=0 :tmi.twitch.tv USERNOTICE #dallas"#

    let userNotice: UserNotice = try TestUtils.parseAndUnwrap(string: string)
    let info: Action.SubInfo = try unwrapInnerValue(action: userNotice.kind)

    XCTAssertTrue(info.isFreeTrial)
    XCTAssertTrue(
      userNotice.parsingLeftovers.isEmpty,
      "Non-empty parsing left-overs: \(userNotice.parsingLeftovers)")
  }
}
