extension UserNotice.Kind {
  public enum SubPlan: String, Sendable, Hashable {
    case followersTier = ""
    case tier1 = "1000"
    case tier2 = "2000"
    case tier3 = "3000"
    case prime = "Prime"
  }

  public struct SubInfo: Sendable, Hashable {
    /// IRC tag: `msg-param-cumulative-months`.
    public private(set) var cumulativeMonths: UInt
    /// IRC tag: `msg-param-should-share-streak`. Nil when absent.
    public private(set) var shouldShareStreak: Bool?
    /// IRC tag: `msg-param-streak-months`. Nil when absent.
    public private(set) var streakMonths: UInt?
    /// IRC tag: `msg-param-sub-plan`.
    public private(set) var subPlan: SubPlan?
    /// IRC tag: `msg-param-sub-plan-name`.
    public private(set) var subPlanName: String
    /// IRC tag: `msg-param-months`. Nil when absent.
    public private(set) var months: UInt?
    /// IRC tag: `msg-param-multimonth-duration`. Nil when absent.
    public private(set) var multimonthDuration: UInt?
    /// IRC tag: `msg-param-multimonth-tenure`. Nil when absent.
    public private(set) var multimonthTenure: Bool?
    /// IRC tag: `msg-param-was-gifted`. Nil when absent.
    public private(set) var wasGifted: Bool?
    /// IRC tag: `msg-param-goal-contribution-type`. Nil when absent.
    public private(set) var goalContributionType: String?
    /// IRC tag: `msg-param-goal-current-contributions`. Nil when absent.
    public private(set) var goalCurrentContributions: String?
    /// IRC tag: `msg-param-goal-description`. Nil when absent.
    public private(set) var goalDescription: String?
    /// IRC tag: `msg-param-goal-target-contributions`. Nil when absent.
    public private(set) var goalTargetContributions: String?
    /// IRC tag: `msg-param-goal-user-contributions`. Nil when absent.
    public private(set) var goalUserContributions: String?
    /// IRC tag: `msg-param-is-free-trial`. `false` when absent.
    public private(set) var isFreeTrial: Bool

    public init(
      cumulativeMonths: UInt,
      shouldShareStreak: Bool? = nil,
      streakMonths: UInt? = nil,
      subPlan: UserNotice.Kind.SubPlan?,
      subPlanName: String,
      months: UInt? = nil,
      multimonthDuration: UInt? = nil,
      multimonthTenure: Bool? = nil,
      wasGifted: Bool? = nil,
      goalContributionType: String? = nil,
      goalCurrentContributions: String? = nil,
      goalDescription: String? = nil,
      goalTargetContributions: String? = nil,
      goalUserContributions: String? = nil,
      isFreeTrial: Bool = false
    ) {
      self.cumulativeMonths = cumulativeMonths
      self.shouldShareStreak = shouldShareStreak
      self.streakMonths = streakMonths
      self.subPlan = subPlan
      self.subPlanName = subPlanName
      self.months = months
      self.multimonthDuration = multimonthDuration
      self.multimonthTenure = multimonthTenure
      self.wasGifted = wasGifted
      self.goalContributionType = goalContributionType
      self.goalCurrentContributions = goalCurrentContributions
      self.goalDescription = goalDescription
      self.goalTargetContributions = goalTargetContributions
      self.goalUserContributions = goalUserContributions
      self.isFreeTrial = isFreeTrial
    }

    internal init() {
      self.init(
        cumulativeMonths: UInt(),
        shouldShareStreak: nil,
        streakMonths: nil,
        subPlan: nil,
        subPlanName: String(),
        months: nil,
        multimonthDuration: nil,
        multimonthTenure: nil,
        wasGifted: nil,
        goalContributionType: nil,
        goalCurrentContributions: nil,
        goalDescription: nil,
        goalTargetContributions: nil,
        goalUserContributions: nil
      )
    }
    init(parser: inout ParametersParser) {
      self.init(
        cumulativeMonths: parser.uint(for: "msg-param-cumulative-months"),
        shouldShareStreak: parser.optionalBool(for: "msg-param-should-share-streak"),
        streakMonths: parser.optionalUInt(for: "msg-param-streak-months"),
        subPlan: parser.userNoticeSubPlan(),
        subPlanName: parser.string(for: "msg-param-sub-plan-name"),
        months: parser.optionalUInt(for: "msg-param-months"),
        multimonthDuration: parser.optionalUInt(for: "msg-param-multimonth-duration"),
        multimonthTenure: parser.optionalBool(for: "msg-param-multimonth-tenure"),
        wasGifted: parser.optionalBool(for: "msg-param-was-gifted"),
        goalContributionType: parser.optionalString(for: "msg-param-goal-contribution-type"),
        goalCurrentContributions: parser.optionalString(
          for: "msg-param-goal-current-contributions"),
        goalDescription: parser.optionalString(for: "msg-param-goal-description"),
        goalTargetContributions: parser.optionalString(for: "msg-param-goal-target-contributions"),
        goalUserContributions: parser.optionalString(for: "msg-param-goal-user-contributions"),
        isFreeTrial: parser.bool(for: "msg-param-is-free-trial")
      )
    }
  }

  public struct ReSubInfo: Sendable, Hashable {
    /// IRC tag: `msg-param-cumulative-months`.
    public private(set) var cumulativeMonths: UInt
    /// IRC tag: `msg-param-should-share-streak`. Nil when absent.
    public private(set) var shouldShareStreak: Bool?
    /// IRC tag: `msg-param-streak-months`. Nil when absent.
    public private(set) var streakMonths: UInt?
    /// IRC tag: `msg-param-sub-plan`.
    public private(set) var subPlan: SubPlan?
    /// IRC tag: `msg-param-sub-plan-name`.
    public private(set) var subPlanName: String
    /// IRC tag: `msg-param-anon-gift`. Nil when absent.
    public private(set) var anonGift: Bool?
    /// IRC tag: `msg-param-months`. Nil when absent.
    public private(set) var months: UInt?
    /// IRC tag: `msg-param-multimonth-duration`. Nil when absent.
    public private(set) var multimonthDuration: UInt?
    /// IRC tag: `msg-param-multimonth-tenure`. Nil when absent.
    public private(set) var multimonthTenure: Bool?
    /// IRC tag: `msg-param-was-gifted`. Nil when absent.
    public private(set) var wasGifted: Bool?
    /// IRC tag: `msg-param-gift-month-being-redeemed`. Nil when absent.
    public private(set) var giftMonthBeingRedeemed: UInt?
    /// IRC tag: `msg-param-gift-months`. Nil when absent.
    public private(set) var giftMonths: UInt?
    /// IRC tag: `msg-param-gifter-id`. Nil when absent.
    public private(set) var gifterID: String?
    /// IRC tag: `msg-param-gifter-login`. Nil when absent.
    public private(set) var gifterLogin: String?
    /// IRC tag: `msg-param-gifter-name`. Nil when absent.
    public private(set) var gifterName: String?
    /// IRC tag: `msg-param-is-free-trial`. `false` when absent.
    public private(set) var isFreeTrial: Bool

    public init(
      cumulativeMonths: UInt,
      shouldShareStreak: Bool? = nil,
      streakMonths: UInt? = nil,
      subPlan: UserNotice.Kind.SubPlan?,
      subPlanName: String,
      anonGift: Bool? = nil,
      months: UInt? = nil,
      multimonthDuration: UInt? = nil,
      multimonthTenure: Bool? = nil,
      wasGifted: Bool? = nil,
      giftMonthBeingRedeemed: UInt? = nil,
      giftMonths: UInt? = nil,
      gifterID: String? = nil,
      gifterLogin: String? = nil,
      gifterName: String? = nil,
      isFreeTrial: Bool = false
    ) {
      self.cumulativeMonths = cumulativeMonths
      self.shouldShareStreak = shouldShareStreak
      self.streakMonths = streakMonths
      self.subPlan = subPlan
      self.subPlanName = subPlanName
      self.anonGift = anonGift
      self.months = months
      self.multimonthDuration = multimonthDuration
      self.multimonthTenure = multimonthTenure
      self.wasGifted = wasGifted
      self.giftMonthBeingRedeemed = giftMonthBeingRedeemed
      self.giftMonths = giftMonths
      self.gifterID = gifterID
      self.gifterLogin = gifterLogin
      self.gifterName = gifterName
      self.isFreeTrial = isFreeTrial
    }

    internal init() {
      self.init(
        cumulativeMonths: UInt(),
        shouldShareStreak: nil,
        streakMonths: nil,
        subPlan: nil,
        subPlanName: String(),
        anonGift: nil,
        months: nil,
        multimonthDuration: nil,
        multimonthTenure: nil,
        wasGifted: nil,
        giftMonthBeingRedeemed: nil,
        giftMonths: nil,
        gifterID: nil,
        gifterLogin: nil,
        gifterName: nil
      )
    }
    init(parser: inout ParametersParser) {
      self.init(
        cumulativeMonths: parser.uint(for: "msg-param-cumulative-months"),
        shouldShareStreak: parser.optionalBool(for: "msg-param-should-share-streak"),
        streakMonths: parser.optionalUInt(for: "msg-param-streak-months"),
        subPlan: parser.userNoticeSubPlan(),
        subPlanName: parser.string(for: "msg-param-sub-plan-name"),
        anonGift: parser.optionalBool(for: "msg-param-anon-gift"),
        months: parser.optionalUInt(for: "msg-param-months"),
        multimonthDuration: parser.optionalUInt(for: "msg-param-multimonth-duration"),
        multimonthTenure: parser.optionalBool(for: "msg-param-multimonth-tenure"),
        wasGifted: parser.optionalBool(for: "msg-param-was-gifted"),
        giftMonthBeingRedeemed: parser.optionalUInt(for: "msg-param-gift-month-being-redeemed"),
        giftMonths: parser.optionalUInt(for: "msg-param-gift-months"),
        gifterID: parser.optionalNonEmptyString(for: "msg-param-gifter-id"),
        gifterLogin: parser.optionalString(for: "msg-param-gifter-login"),
        gifterName: parser.optionalString(for: "msg-param-gifter-name"),
        isFreeTrial: parser.bool(for: "msg-param-is-free-trial")
      )
    }
  }

}

extension UserNotice.Kind.SubInfo {
  static let optionalKeyGroups: [[String]] = [
    ["msg-param-should-share-streak"],
    ["msg-param-streak-months"],
    ["msg-param-months"],
    ["msg-param-multimonth-duration"],
    ["msg-param-multimonth-tenure"],
    ["msg-param-was-gifted"],
    ["msg-param-goal-contribution-type"],
    ["msg-param-goal-current-contributions"],
    ["msg-param-goal-description"],
    ["msg-param-goal-target-contributions"],
    ["msg-param-goal-user-contributions"],
    ["msg-param-is-free-trial"],
  ]
}

extension UserNotice.Kind.ReSubInfo {
  static let optionalKeyGroups: [[String]] = [
    ["msg-param-should-share-streak"],
    ["msg-param-streak-months"],
    ["msg-param-anon-gift"],
    ["msg-param-months"],
    ["msg-param-multimonth-duration"],
    ["msg-param-multimonth-tenure"],
    ["msg-param-was-gifted"],
    ["msg-param-gift-month-being-redeemed"],
    ["msg-param-gift-months"],
    ["msg-param-gifter-id"],
    ["msg-param-gifter-login"],
    ["msg-param-gifter-name"],
    ["msg-param-is-free-trial"],
  ]
}
