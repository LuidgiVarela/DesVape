// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get reasonsPrivate => 'Just for you. Saved on this device.';

  @override
  String get reasonsEmpty => 'What makes this journey worth it for you?';

  @override
  String get reasonLabel => 'My reason';

  @override
  String get removeReason => 'Remove reason';

  @override
  String get addReason => 'Add reason';

  @override
  String get saveReasons => 'Save my reasons';

  @override
  String get editReasons => 'Edit my reasons';

  @override
  String get rememberYourReasons => 'Remember why you started';

  @override
  String get mascotSoundLabel => 'Penguin sound';

  @override
  String get mascotSoundHint => 'A quiet chirp when you tap.';

  @override
  String get recentPuffsLess => 'You took fewer puffs in the last 3 full days than in the previous 3.';

  @override
  String get recentPuffsMore => 'You took more puffs in the last 3 full days than in the previous 3. Take it one day at a time.';

  @override
  String get recentPuffsSteady => 'Your puff count stayed steady across the last two 3-day periods.';

  @override
  String get puffTimingTitle => 'When you vape most';

  @override
  String get puffTimingEmpty => 'Keep logging to see when you vape most.';

  @override
  String get puffTimingScope => 'Timed entries · all history';

  @override
  String get puffTimingBalanced => 'No clear pattern';

  @override
  String get puffTimingBalancedBody => 'There is no clear time when you vape most.';

  @override
  String get puffTimingOvernight => 'Overnight';

  @override
  String get puffTimingMorning => 'Morning';

  @override
  String get puffTimingAfternoon => 'Afternoon';

  @override
  String get puffTimingEvening => 'Evening';

  @override
  String get puffTimingOvernightBody => 'You vape most overnight.';

  @override
  String get puffTimingMorningBody => 'You vape most in the morning.';

  @override
  String get puffTimingAfternoonBody => 'You vape most in the afternoon.';

  @override
  String get puffTimingEveningBody => 'You vape most in the evening.';

  @override
  String get authConfigMissing => 'This build is missing account configuration. Start the app with config/local.json.';

  @override
  String get authStorageUnavailable => 'Could not access your secure session. In iOS Simulator, reinstall the signed build with Keychain enabled and reopen the app. Your data is still there.';

  @override
  String get authStartupFailed => 'Could not start the account service. Close and reopen the app. If this continues, check the build configuration.';

  @override
  String get authCompleteFields => 'Complete the fields below to continue.';

  @override
  String get authEmailTitle => 'Check your email';

  @override
  String get authSignupSent => 'We sent confirmation instructions to:';

  @override
  String get authSignupInstructions => 'Open the link on the device where you signed up. Check spam too. If this email already has an account, try signing in or resetting your password.';

  @override
  String get authRecoverySent => 'If an account exists for this email, we will send a password reset link. Check spam too.';

  @override
  String get authBackToForm => 'Use a different email';

  @override
  String get authNetworkError => 'Could not connect. Check your internet connection and try again.';

  @override
  String get authInvalidCredentials => 'Incorrect email or password. Check both and try again.';

  @override
  String get authUnconfirmed => 'Confirm your email before signing in. Look for the confirmation in your inbox or spam folder.';

  @override
  String get authRateLimit => 'Too many attempts. Wait a few minutes and try again.';

  @override
  String get authPasswordRejected => 'Your password does not meet the requirements or matches your previous one. Choose a stronger password.';

  @override
  String get authSignupUnavailable => 'Email sign-up is currently unavailable. Try again later.';

  @override
  String get authEmailRejected => 'This email cannot be used to sign up. Check the address or try another one.';

  @override
  String get authExistingAccount => 'There is already an account for this email. Sign in or reset your password.';

  @override
  String get authExpiredLink => 'This link has expired or could not be verified. Request a new one and open it on the same device.';

  @override
  String get authPasswordRequired => 'Enter your password.';

  @override
  String get progressRecentSummary => 'See your progress day by day.';

  @override
  String get chartNoDataHint => 'Days without entries are left blank.';

  @override
  String get appName => 'DesVape';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Create account';

  @override
  String get recoverAccount => 'Reset password';

  @override
  String get newPassword => 'New password';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get authHeadline => 'Your next step\nstarts here.';

  @override
  String get authSubtitle => 'Your own account. A journey at your own pace.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get passwordInvalid => 'Use 8 to 128 characters.';

  @override
  String get passwordMismatch => 'The passwords must match.';

  @override
  String get authError => 'Could not finish. Check your details and connection.';

  @override
  String get credentialsError => 'Check your email and password. Confirm your email if needed.';

  @override
  String get authEmailSent => 'Check your email to continue. If an eligible account exists, you will receive instructions.';

  @override
  String get sendRecovery => 'Send instructions';

  @override
  String get savePassword => 'Save new password';

  @override
  String get forgotPassword => 'Forgot my password';

  @override
  String get authSetup => 'Account connection is unavailable. Check the app configuration and restart.';

  @override
  String get guestAccess => 'Continue without an account · development';

  @override
  String get signOut => 'Sign out';

  @override
  String get guestAccount => 'Local development mode';

  @override
  String get accountEmailHint => 'Journey sync is optional and can be turned on in Settings.';

  @override
  String get profilePending => 'Local changes are waiting to sync.';

  @override
  String get syncProfile => 'Sync profile';

  @override
  String get profileSyncError => 'Could not sync right now. Your local data was kept.';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get photoConfirm => 'Use this photo';

  @override
  String get photoPreview => 'Your photo';

  @override
  String get photoError => 'Could not use this photo. Check gallery permissions and your connection.';

  @override
  String get photoHint => 'The photo will be saved to your account. The circular crop uses the center of the image.';

  @override
  String get accountSection => 'Your account';

  @override
  String get freePlanLabel => 'Free plan';

  @override
  String get photoSignIn => 'Sign in to add your photo.';

  @override
  String get blockTitle => 'A space for every piece.';

  @override
  String get blockHint => 'Fit all the pieces into the spaces.';

  @override
  String get blockRound => 'Round';

  @override
  String get blockPlaced => 'Piece placed';

  @override
  String get blockRetry => 'Play another puzzle';

  @override
  String get blockNoFit => 'This piece does not fit here. Try another space.';

  @override
  String get blockEnd => 'Has the craving passed?';

  @override
  String get blockOption => 'Shape-fitting puzzle';

  @override
  String get blockOptionHint => 'One shape at a time · 30–60 seconds';

  @override
  String get blockNext => 'Next round';

  @override
  String get blockDone => 'Everything fits.';

  @override
  String get plusPill => 'Plus ✦';

  @override
  String get premiumUnavailable => 'Plus is not yet available to buy. Explore the preview without being charged.';

  @override
  String get mascotAlt => 'DesVape companion';

  @override
  String get logoutHint => 'Your entries stay on this device and reappear when you sign in to the same account.';

  @override
  String get profileNameOnly => 'Name';

  @override
  String get profileSynced => 'Profile synced';

  @override
  String get plusHome => 'Explore DesVape Plus';

  @override
  String get plusHomeHint => 'A preview of the next step';

  @override
  String get personalSection => 'Your profile';

  @override
  String get editPersonal => 'Edit profile';

  @override
  String get nameLabel => 'What should we call you?';

  @override
  String get nameHint => 'Your name or nickname';

  @override
  String get personalHint => 'Only on this device. You can leave the name blank.';

  @override
  String get avatarLabel => 'Choose your symbol';

  @override
  String get avatarWind => 'Wind';

  @override
  String get avatarHorizon => 'Horizon';

  @override
  String get avatarSpark => 'Spark';

  @override
  String get avatarTide => 'Tide';

  @override
  String get savePersonal => 'Save profile';

  @override
  String get invalidName => 'Use up to 40 characters, with no line breaks.';

  @override
  String get appearanceSystem => 'Automatic';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get saveAppearance => 'Use this appearance';

  @override
  String get personalFallback => 'Your space';

  @override
  String get personalSaved => 'Profile updated';

  @override
  String get fittingOption => 'Fit the pieces';

  @override
  String get fittingHint => 'A small mosaic · up to 2 minutes';

  @override
  String get fittingTitle => 'Every piece in its place.';

  @override
  String get fittingInstruction => 'Pick a piece and tap the matching space, or drag it into place.';

  @override
  String get fittingFinished => 'Everything fits. How are you feeling?';

  @override
  String get fittingTimeUp => 'You can leave it here. How are you feeling?';

  @override
  String get fittingPiece => 'Piece';

  @override
  String get fittingSlot => 'Space';

  @override
  String get fittingPlaced => 'Placed';

  @override
  String get fittingSelected => 'Selected';

  @override
  String get fittingNext => 'Next mosaic';

  @override
  String get fittingStage => 'Mosaic';

  @override
  String get plusBenefitTitle => 'More support for your journey.';

  @override
  String get plusBenefitBody => 'More ways to pause, understand your habits, and move forward with intention.';

  @override
  String get plusPreviewNote => 'Planned · no charges';

  @override
  String get plusFreeNote => 'Your name, avatar, themes, and current tools remain free.';

  @override
  String get plansTitle => 'Plans';

  @override
  String get plansPreview => 'Preview · no charges';

  @override
  String get plansHeading => 'More possibilities.\nAt your own pace.';

  @override
  String get plansNotice => 'All current features are still available. Premium is in planning.';

  @override
  String get freePlan => 'Free';

  @override
  String get availableNow => 'Available today';

  @override
  String get premiumPlan => 'DesVape Plus';

  @override
  String get plannedLabel => 'Planned';

  @override
  String get premiumNotice => 'Proposed features are not available yet. Prices and terms will be set before launch.';

  @override
  String get freeTracking => 'Log and undo puffs';

  @override
  String get freeTimer => 'Vape-free time and restarts';

  @override
  String get freeProgress => 'Charts, history, and current milestones';

  @override
  String get freeCraving => 'Breathing, memory, and shape puzzles';

  @override
  String get premiumHistory => 'History insights and filters';

  @override
  String get premiumAchievements => 'Advanced milestones';

  @override
  String get premiumPersonalization => 'Exclusive themes and new activities';

  @override
  String get premiumGuidance => 'Guided plan';

  @override
  String get keepFree => 'Continue with Free';

  @override
  String get viewPlans => 'Explore plans';

  @override
  String get appearanceLabel => 'Appearance';

  @override
  String get systemAppearance => 'Automatic · follows your device';

  @override
  String get chartDetails => 'How to read the charts';

  @override
  String get chartReduceShort => 'Puffs per day · line = target';

  @override
  String get chartQuitShort => 'Puffs per day · today is partial';

  @override
  String get mapShort => '28 days · tap for details';

  @override
  String get chartEmptyKey => 'Blank: no information · dark green: zero';

  @override
  String get chartTimeEmptyKey => 'Blank: no interval recorded';

  @override
  String get previousSession => 'Previous streak';

  @override
  String get olderSession => 'Ended streak';

  @override
  String get showAchievements => 'See milestones';

  @override
  String get focusTitle => 'Your next step';

  @override
  String get focusScheduled => 'Your start is scheduled. Find a break that feels right for you.';

  @override
  String get focusFirstHour => 'One hour at a time. You can start with a break.';

  @override
  String get focusPause => 'If a craving comes up, take a break.';

  @override
  String get focusObserve => 'Notice your habits. Log them without judgment.';

  @override
  String get focusContinue => 'Today was difficult. The next step is still yours.';

  @override
  String get openSupport => 'Find an activity';

  @override
  String get journeyNarrativeTitle => 'Your journey is here.';

  @override
  String get journeyNarrativeEmpty => 'You already took the first step: you chose to start.';

  @override
  String journeyNarrative(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You got through $countString cravings. Every break is part of your story.',
      one: 'You got through one craving. That step is part of your story.',
    );
    return '$_temp0';
  }

  @override
  String get journeyHistoryNote => 'Starting again does not erase what came before.';

  @override
  String get showOlderSessions => 'Show previous streaks';

  @override
  String get showFewerSessions => 'Show less';

  @override
  String get recentChartCaption => 'A week of your journey';

  @override
  String get supportHeading => 'Let’s get through this together.';

  @override
  String get supportSubtitle => 'Choose something to do for the next few minutes.';

  @override
  String get breathingOption => 'Breathe for 60 seconds';

  @override
  String get breathingHint => 'A gentle pace, no rush.';

  @override
  String get puzzleOption => 'Take your mind off it';

  @override
  String get puzzleHint => 'Find the matching pairs · up to 2 minutes.';

  @override
  String get waitOption => 'Wait 5 minutes';

  @override
  String get waitHint => 'You do not have to solve everything right now.';

  @override
  String get memoryTitle => 'One pair at a time.';

  @override
  String get memoryInstruction => 'Tap two tiles and find all 8 pairs.';

  @override
  String get memoryFinished => 'You found the pairs. How are you feeling?';

  @override
  String get memoryTimeUp => 'That is enough for today. How are you feeling?';

  @override
  String get urgePassed => 'Has the craving passed?';

  @override
  String get chooseAnother => 'Not yet. Choose another activity';

  @override
  String get backToSupport => 'Back to activities';

  @override
  String memoryHidden(int position) {
    final intl.NumberFormat positionNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String positionString = positionNumberFormat.format(position);

    return 'Tile $positionString, face down';
  }

  @override
  String memoryVisible(int position, int symbol) {
    final intl.NumberFormat positionNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String positionString = positionNumberFormat.format(position);
    final intl.NumberFormat symbolNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String symbolString = symbolNumberFormat.format(symbol);

    return 'Tile $positionString, symbol $symbolString';
  }

  @override
  String memoryMatched(int symbol) {
    final intl.NumberFormat symbolNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String symbolString = symbolNumberFormat.format(symbol);

    return 'Pair found, symbol $symbolString';
  }

  @override
  String shortDays(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString days',
      one: '1 day',
      zero: '0 days',
    );
    return '$_temp0';
  }

  @override
  String milestoneRemaining(String time) {
    return '$time left in this streak';
  }

  @override
  String get totalCravingsLabel => 'Cravings managed';

  @override
  String get shortBestLabel => 'Best streak';

  @override
  String get shortTotalLabel => 'Total time';

  @override
  String get lessIntensity => '0 puffs';

  @override
  String get moreIntensity => 'More puffs';

  @override
  String get historyMap => 'Your habits, day by day';

  @override
  String get historyMapHint => 'Last 28 days · tap a day for details.';

  @override
  String get puffChartHint => 'Logged puffs · the marker shows each day’s target. Today is partial.';

  @override
  String get quitChartHint => 'Puffs logged per day. A recorded zero is positive; missing entries do not confirm zero. Today is partial.';

  @override
  String get heatmapPuffLegend => 'Fewer puffs = darker green. Recorded zeros are highlighted most.';

  @override
  String get heatmapQuitLegend => 'Fewer puffs = darker green. Recorded zeros are highlighted most.';

  @override
  String hoursRecorded(String hours) {
    return '$hours h logged';
  }

  @override
  String get yourNumbers => 'Your starting point';

  @override
  String get preferencesSection => 'Preferences';

  @override
  String get aboutSection => 'About DesVape';

  @override
  String get localProfileLabel => 'Your journey';

  @override
  String get currentGoalLabel => 'Your goal';

  @override
  String get recentEvolution => 'Recent progress';

  @override
  String get tagline => 'One step at a time, at your own pace.';

  @override
  String get todayTab => 'Today';

  @override
  String get progressTab => 'Progress';

  @override
  String get profileTab => 'Profile';

  @override
  String get communityTab => 'Community';

  @override
  String get todayTitle => 'Your space to start again';

  @override
  String get todaySubtitle => 'Small steps count too. We are preparing this space for you.';

  @override
  String get previewLabel => 'Preview · in development';

  @override
  String get progressTitle => 'Progress';

  @override
  String get progressDescription => 'You can follow your journey here.';

  @override
  String get goalTitle => 'Today’s target';

  @override
  String get goalDescription => 'A space for goals that suit your pace.';

  @override
  String get timeTitle => 'Time vape-free';

  @override
  String get timeDescription => 'Your time will appear here once you start.';

  @override
  String get cravingTitle => 'I have a craving';

  @override
  String get cravingDescription => 'Short activities to help you take a break are coming soon.';

  @override
  String get progressPageTitle => 'Every step counts';

  @override
  String get progressPageDescription => 'Your history and milestones will appear here. There are no entries in this version yet.';

  @override
  String get profilePageTitle => 'Make it yours';

  @override
  String get profilePageDescription => 'Your preferences will appear here. This version works offline and does not require an account.';

  @override
  String get adultNotice => 'For people aged 18 and over.';

  @override
  String get productNotice => 'DesVape does not provide medical diagnosis or treatment.';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get backToToday => 'Go to Today';

  @override
  String get loadRetry => 'Could not open your data. Try again';

  @override
  String get saveError => 'Could not save. Your previous entries are still here. Try again.';

  @override
  String get saving => 'Saving…';

  @override
  String get welcomeTitle => 'Your pace. Your progress.';

  @override
  String get welcomeBody => 'Track your progress as you cut down or quit vaping.';

  @override
  String get startButton => 'Get started';

  @override
  String get continueButton => 'Continue';

  @override
  String get backButton => 'Back';

  @override
  String get goalQuestion => 'What is your goal right now?';

  @override
  String get quitGoal => 'I want to quit';

  @override
  String get reduceGoal => 'I want to cut down';

  @override
  String get quitExplanation => 'Track your vape-free time and milestones.';

  @override
  String get reduceExplanation => 'Set smaller targets and cut down gradually.';

  @override
  String get consumptionQuestion => 'How much do you vape now?';

  @override
  String get estimateHint => 'An estimate is enough.';

  @override
  String get puffsPerDay => 'Approximate puffs per day';

  @override
  String get spendPerPurchase => 'Approximate cost per purchase or replacement';

  @override
  String get purchaseFrequency => 'How often you purchase or replace it';

  @override
  String get weekly => 'Every 7 days';

  @override
  String get fortnightly => 'Every 14 days';

  @override
  String get monthly => 'Every 30 days';

  @override
  String get invalidPuffs => 'Enter a whole number from 1 to 100,000.';

  @override
  String get invalidSpend => 'Enter an amount from 0 to 1,000,000.00, without a thousands separator.';

  @override
  String get startQuestion => 'When would you like to start?';

  @override
  String get targetQuestion => 'What feels like a realistic starting target?';

  @override
  String get startNow => 'Now';

  @override
  String get startNowHint => 'The timer starts when you finish this summary.';

  @override
  String get chooseDate => 'Choose a date';

  @override
  String get futureDateHint => 'Choose a future start date.';

  @override
  String get targetHint => 'We suggest around 20% fewer puffs. Adjust to what feels manageable.';

  @override
  String get dailyTarget => 'Maximum puffs per day';

  @override
  String get invalidTarget => 'Choose a target between 1 and your starting puff count.';

  @override
  String get summaryTitle => 'Your starting point';

  @override
  String get startJourney => 'Start my journey';

  @override
  String summaryPuffs(int value) {
    final intl.NumberFormat valueNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$valueString puffs/day',
      one: '1 puff/day',
    );
    return 'Starting usage: $_temp0';
  }

  @override
  String summaryTarget(int value) {
    final intl.NumberFormat valueNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$valueString puffs/day',
      one: '1 puff/day',
      zero: '0 puffs/day',
    );
    return 'Starting target: $_temp0';
  }

  @override
  String summarySpend(String amount, String period) {
    return 'Estimated spending: $amount · $period';
  }

  @override
  String summaryDate(String date) {
    return 'Start: $date';
  }

  @override
  String onboardingStep(int step) {
    final intl.NumberFormat stepNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String stepString = stepNumberFormat.format(step);

    return 'Step $stepString of 4';
  }

  @override
  String get todayHeading => 'Today, at your own pace';

  @override
  String puffCounter(int count, int target) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat targetNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$targetString puffs',
      one: '1 puff',
    );
    return '$countString / $_temp0';
  }

  @override
  String remainingPuffs(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString puffs left in today’s target.',
      one: '1 puff left in today’s target.',
      zero: '0 puffs left in today’s target.',
    );
    return '$_temp0';
  }

  @override
  String get overTarget => 'You went over your target today. You can carry on tomorrow.';

  @override
  String baselineComparison(String percent) {
    return 'Today’s count is $percent% of your estimated starting usage.';
  }

  @override
  String get recordPuff => '+ Log puff';

  @override
  String undoPuff(String date) {
    return 'Undo last entry ($date)';
  }

  @override
  String get confirmDay => 'Confirm today’s entries';

  @override
  String get confirmedDay => 'Today’s entries are confirmed. You can still add puffs.';

  @override
  String get zeroHint => 'No puffs logged yet. Confirm your entries to tell a zero-use day from a day without data.';

  @override
  String get provisionalHint => 'Today is still in progress. The target is checked at the end of the day.';

  @override
  String cravingsToday(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString cravings managed today',
      one: '1 craving managed today',
      zero: '0 cravings managed today',
    );
    return '$_temp0';
  }

  @override
  String get personalProgress => 'Your personal progress';

  @override
  String withinDays(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString days within target',
      one: '1 day within target',
      zero: '0 days within target',
    );
    return '$_temp0';
  }

  @override
  String bestStreak(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString days',
      one: '1 day',
      zero: '0 days',
    );
    return 'Best streak: $_temp0';
  }

  @override
  String durationLabel(int days, int hours, int minutes) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);
    final intl.NumberFormat hoursNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String hoursString = hoursNumberFormat.format(hours);
    final intl.NumberFormat minutesNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String minutesString = minutesNumberFormat.format(minutes);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$daysString days',
      one: '1 day',
      zero: '0 days',
    );
    String _temp1 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hoursString hours',
      one: '1 hour',
      zero: '0 hours',
    );
    String _temp2 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutesString minutes',
      one: '1 minute',
      zero: '0 minutes',
    );
    return '$_temp0, $_temp1 and $_temp2';
  }

  @override
  String get timeWithoutVape => 'Time vape-free';

  @override
  String startDateLabel(String date) {
    return 'Start: $date';
  }

  @override
  String scheduledStart(String date) {
    return 'Your start is scheduled for $date.';
  }

  @override
  String get estimatedAvoided => 'Estimated spending avoided';

  @override
  String get moneyExplanation => 'An estimate based on the average spending you entered and the vape-free periods you logged. It does not represent confirmed savings.';

  @override
  String nextQuitMilestone(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$daysString days',
      one: '1 day',
    );
    return 'Next milestone: $_temp0';
  }

  @override
  String get allMilestones => 'You reached the first milestones. Keep going at your own pace.';

  @override
  String get relapseTitle => 'Log vape use?';

  @override
  String get relapseBody => 'This does not erase your progress. We will log 1 puff and start a new streak now, keeping the previous one.';

  @override
  String get relapseConfirm => 'Log and restart';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get beforeStartUse => 'This will be logged without changing your start date.';

  @override
  String get lastSevenDays => 'Last 7 days';

  @override
  String get noRecord => 'No data';

  @override
  String dayRecord(int count, int target) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);
    final intl.NumberFormat targetNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString puffs',
      one: '1 puff',
      zero: '0 puffs',
    );
    return '$_temp0 · target $targetString';
  }

  @override
  String get dayInProgress => 'In progress';

  @override
  String get withinTarget => 'Within target';

  @override
  String get aboveTarget => 'Above target';

  @override
  String get noCompletedDays => 'Progress appears after your first full day with entries.';

  @override
  String evolutionLess(String percent) {
    return 'Logged average: $percent% below your starting estimate.';
  }

  @override
  String evolutionMore(String percent) {
    return 'Logged average: $percent% above your starting estimate.';
  }

  @override
  String get historyHint => 'Days without data do not count as vape-free days. A break does not erase your milestones.';

  @override
  String get totalQuitTime => 'Total vape-free time';

  @override
  String get longestQuitTime => 'Longest streak';

  @override
  String journeyStart(String date) {
    return 'Journey started: $date';
  }

  @override
  String get sessionHistory => 'Streak history';

  @override
  String get activeSession => 'Current streak';

  @override
  String sessionPeriod(String start, String end) {
    return '$start to $end';
  }

  @override
  String get achievementsTitle => 'Personal milestones';

  @override
  String get noAchievements => 'Your milestones will appear here one step at a time.';

  @override
  String get firstRecordAward => 'First entry';

  @override
  String get firstDayAward => 'First day within target';

  @override
  String get threeDaysAward => '3 days of consistency';

  @override
  String get sevenDaysAward => '7 days of consistency';

  @override
  String get firstCravingAward => 'First craving managed';

  @override
  String get tenCravingsAward => '10 cravings managed';

  @override
  String quitDaysAward(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$daysString days vape-free',
      one: '1 day vape-free',
    );
    return '$_temp0';
  }

  @override
  String get cravingHeading => 'Hold on for a moment.';

  @override
  String get cravingBody => 'Stay with it a little longer. Go at your own pace.';

  @override
  String get breatheIn => 'Breathe in gently';

  @override
  String get breatheOut => 'Breathe out slowly';

  @override
  String get breatheOwnPace => 'Breathe however feels comfortable, or just follow the timer.';

  @override
  String secondsRemaining(int seconds) {
    final intl.NumberFormat secondsNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$secondsString seconds',
      one: '1 second',
      zero: '0 seconds',
    );
    return '$_temp0';
  }

  @override
  String get cravingReady => 'The break is over. How was it for you?';

  @override
  String get cravingDone => 'I got through this craving';

  @override
  String get cravingFeedback => 'You made time for a break. One step at a time.';

  @override
  String get leavePause => 'Go back without logging';

  @override
  String get profileLocal => 'Choose in Settings whether to sync your journey across devices.';

  @override
  String get notificationsNotEnabled => 'Notifications are off. No permission was requested.';

  @override
  String profileGoal(String goal) {
    return 'Goal: $goal';
  }

  @override
  String dailyAverageSpend(String amount) {
    return 'Estimated average spending: $amount/day';
  }

  @override
  String get optionalSpend => 'Spending and frequency · optional';

  @override
  String get paywallTitle => 'Continue your journey';

  @override
  String get paywallSubtitle => 'Keep DesVape by your side as you cut down or quit vaping.';

  @override
  String get paywallProgress => 'Track your progress';

  @override
  String get paywallCraving => 'Get through cravings';

  @override
  String get paywallGoals => 'Targets and milestones';

  @override
  String get paywallHistory => 'See how far you’ve come';

  @override
  String trialPreview(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$daysString free days',
      one: '1 free day',
    );
    return '$_temp0';
  }

  @override
  String get monthlyPlan => 'Monthly';

  @override
  String get fullExperience => 'The full experience';

  @override
  String get pricePending => 'Price not yet set';

  @override
  String get billingPreviewNotice => 'Subscription preview. This version will not start any purchase or trial.';

  @override
  String get billingTermsPreview => 'After the free period, your subscription renews automatically. Cancel anytime.';

  @override
  String get trialUnavailable => 'Free trial coming soon';

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get restoreUnavailable => 'Restore will be available when purchases are integrated.';

  @override
  String get restoreNoAccess => 'No active subscription was found.';

  @override
  String get developmentContinue => 'Try the app · development mode';

  @override
  String get developmentAccessHint => 'Temporary access for testing. No trial or subscription.';

  @override
  String get backToApp => 'Back to the app';

  @override
  String get accountPreferences => 'Account and preferences';

  @override
  String get subscriptionInactive => 'Subscription not active';

  @override
  String get subscriptionTrial => 'Trial active';

  @override
  String get subscriptionActive => 'Subscription active';

  @override
  String get subscriptionExpired => 'Subscription expired';

  @override
  String get subscriptionPreview => 'Development access';

  @override
  String get subscriptionLoadFailed => 'Could not verify your access. Try again.';

  @override
  String get subscriptionRetry => 'Check access';

  @override
  String get paywallStartingPoint => 'Your starting point';

  @override
  String get blockTapHint => 'Tap a piece, then a space. Tap a placed piece to remove it.';

  @override
  String get blockOccupied => 'Occupied';

  @override
  String get blockEmpty => 'Empty';

  @override
  String get urgeYes => 'Yes, it passed';

  @override
  String get urgeNotYet => 'Not yet';

  @override
  String get myReasons => 'My reasons';

  @override
  String get rememberReasons => 'What made you start? Take a moment to remember why this change matters to you.';

  @override
  String trialFullAccess(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$daysString free days to use all of DesVape.',
      one: '1 free day to use all of DesVape.',
    );
    return '$_temp0';
  }

  @override
  String startTrialDays(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Start $daysString free days',
      one: 'Start 1 free day',
    );
    return '$_temp0';
  }

  @override
  String get bestChoice => 'Best choice';

  @override
  String get billingPreviewBadge => 'Preview · no charges';

  @override
  String get quarterlyPlan => 'Quarterly';

  @override
  String get blockRemove => 'Remove piece';

  @override
  String get blockOutside => 'Outside the shape';

  @override
  String get activityHubTitle => 'Keep my mind busy';

  @override
  String get activityHubSubtitle => 'Short activities to shift your focus for a few minutes.';

  @override
  String get activityShortSession => 'A quick game';

  @override
  String get activityDuration => 'About 2–4 minutes';

  @override
  String get activityContinue => 'Keep playing';

  @override
  String get pathsTitle => 'Paths';

  @override
  String get pathsDescription => 'Rotate the pieces to connect the entrance to the exit.';

  @override
  String get shapesTitle => 'Shapes';

  @override
  String get shapesDescription => 'Fit all the pieces into the outline.';

  @override
  String get gardenTitle => 'Matching Garden';

  @override
  String get gardenDescription => 'Find matching pairs and exercise your memory.';

  @override
  String get detailsTitle => 'Hidden Details';

  @override
  String get detailsDescription => 'Find the hidden objects in the scene.';

  @override
  String get activityUndo => 'Undo';

  @override
  String get activityReset => 'Start over';

  @override
  String get activityHint => 'Hint';

  @override
  String get activitySkip => 'Skip level';

  @override
  String get activityEntry => 'Entrance';

  @override
  String get activityExit => 'Exit';

  @override
  String activityPhase(int current) {
    final intl.NumberFormat currentNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);

    return 'Level $currentString';
  }

  @override
  String pathCell(int row, int column) {
    final intl.NumberFormat rowNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String rowString = rowNumberFormat.format(row);
    final intl.NumberFormat columnNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String columnString = columnNumberFormat.format(column);

    return 'Piece in row $rowString, column $columnString. Tap to rotate.';
  }

  @override
  String gardenPairs(int found, int total) {
    final intl.NumberFormat foundNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String foundString = foundNumberFormat.format(found);
    final intl.NumberFormat totalNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$foundString of $totalString pairs found';
  }

  @override
  String get activityRetry => 'Try again';

  @override
  String get activitySaveError => 'Could not save right now. Your progress on this screen was kept.';

  @override
  String get activityAssetError => 'Could not open the scene.';

  @override
  String get activityLevels => 'Levels';

  @override
  String get activitySkipped => 'Another challenge, at your own pace.';

  @override
  String get activityComplete => 'Level complete';

  @override
  String get activityNext => 'Next level';

  @override
  String get activityFinishSession => 'Finish here';

  @override
  String get activityCheckIn => 'How is the craving now?';

  @override
  String get activityPassed => 'It passed';

  @override
  String get activityReduced => 'It eased';

  @override
  String get activityStrong => 'Still strong';

  @override
  String get activityOneMore => 'Play one more level';

  @override
  String get activityOtherGame => 'Choose another game';

  @override
  String get detailsSceneLabel => 'Illustrated scene to explore. Zoom in to look for the objects.';

  @override
  String get detailsZoom => 'Pinch to zoom in and explore the scene.';

  @override
  String get objectKey => 'Key';

  @override
  String get objectBlueCup => 'Blue cup';

  @override
  String get objectScissors => 'Scissors';

  @override
  String get objectWateringCan => 'Watering can';

  @override
  String get objectButterfly => 'Butterfly';

  @override
  String get objectApple => 'Apple';

  @override
  String get objectBird => 'Bird';

  @override
  String get objectBook => 'Book';

  @override
  String get objectOchreBook => 'Closed yellow book';

  @override
  String get objectWhiteCup => 'White cup';

  @override
  String get objectShell => 'Shell';

  @override
  String get couldNotOpenThePage => 'Could not open the page. Check your connection and try again.';

  @override
  String get finishSigningInInYour => 'Finish signing in in your browser. If you closed it or canceled, go back to the options below.';

  @override
  String get youCanceledSignInYou => 'You canceled sign-in. You can try again whenever you’re ready.';

  @override
  String get couldNotOpenTheBrowser => 'Could not open the browser. Try again or use email.';

  @override
  String get thisSignInMethodIs => 'This sign-in method is not configured in this version. Continue with email.';

  @override
  String get couldNotStartSignIn => 'Could not start sign-in. Try again or use email.';

  @override
  String get couldNotVerifyTheSign => 'Could not verify the sign-in response. Try signing in again.';

  @override
  String get backToSignInOptions => 'Back to sign-in options';

  @override
  String get continueWithEmail => 'Continue with email';

  @override
  String get alreadyHaveAnAccountSign => 'Already have an account? Sign in';

  @override
  String get continueWithoutAnAccountDevelopment => 'Continue without an account • development';

  @override
  String get cancelPasswordRecovery => 'Cancel password recovery';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get yourAccountProfilePhotoAnd => 'Your account, profile, photo, and synced journey will be deleted. This will erase the journey, reasons, and entries for this account on this device. This cannot be undone. Delete local data on your other devices separately.';

  @override
  String get deletingYourAccountDoesNot => 'Deleting your account does not cancel your store subscription. Cancel it in your store’s subscription settings before continuing.';

  @override
  String get iUnderstandAndWantTo => 'I understand and want to delete my account permanently';

  @override
  String get deleting => 'Deleting…';

  @override
  String get finishCleanupOnThisDevice => 'Finish cleanup on this device';

  @override
  String get deletePermanently => 'Delete permanently';

  @override
  String get yourAccountWasDeletedFrom => 'Your account was deleted from the server, but cleanup or sign-out on this device is still pending. Tap Finish to try again.';

  @override
  String get deletingAnAppleLinkedAccount => 'Deleting an Apple-linked account requires server-side authorization revocation. This request did not delete anything.';

  @override
  String get deletionDidNotFinishYour => 'Deletion did not finish. Your photo may already be gone, but your account and local entries were kept. Try again.';

  @override
  String get couldNotConfirmDeletionWith => 'Could not confirm deletion with this session. Your local data was kept. Sign in again or contact support.';

  @override
  String get couldNotConfirmDeletionYour => 'Could not confirm deletion. Your local data was kept. Check your connection and try again.';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get togetherAtOurOwnPace => 'Together, at our own pace.';

  @override
  String get beTheFirstToJoin => 'Be the first to join.';

  @override
  String get confirmYourParticipation => 'Confirm your participation';

  @override
  String get joinIfYouWant => 'Join if you want';

  @override
  String get yourProfileWillReappearAfter => 'Your profile will reappear after you accept. We will keep your display identity and shared photo.';

  @override
  String get otherParticipantsWillSeeYour => 'Other participants will see your penguin, rank, weekly and all-time XP, and the identity you choose.';

  @override
  String get eachCoinEarnedFromActivities => 'Each coin earned from activities counts as 1 XP. Purchases do not reduce XP. Your usage, vape-free time, and other journey entries stay private.';

  @override
  String get useMyDisplayName => 'Use my display name';

  @override
  String get whenThisIsOffYou => 'When this is off, you appear as Penguin followed by a code. Changes to your name are screened before they appear.';

  @override
  String get showMyPhoto => 'Show my photo';

  @override
  String get sendsACopyOfThis => 'Sends a copy of this photo for review. If approved, it stays visible until you leave.';

  @override
  String get yourAvatarWillBeThe => 'Your avatar will be the penguin.';

  @override
  String get iAmOrOlder => 'I am 18 or older.';

  @override
  String get iAgreeToShareThis => 'I agree to share this data with the community.';

  @override
  String communityRulesVersionArg(Object arg1) {
    return 'Community rules · version $arg1';
  }

  @override
  String get onlyUseANameAnd => 'Only use a name and photo you have the right to share. Respect other people. Do not post offensive, discriminatory, sexual, violent, or illegal content, share other people’s personal information, impersonate anyone, or manipulate the rankings. Photos are reviewed. You can report or block profiles. Moderators may remove photos or suspend participation.';

  @override
  String get iHaveReadAndAccept => 'I have read and accept the community rules.';

  @override
  String get confirming => 'Confirming…';

  @override
  String get confirmParticipation => 'Confirm participation';

  @override
  String get joinTheCommunity => 'Join the community';

  @override
  String get leaveTheCommunity => 'Leave the community';

  @override
  String get youCanLeaveAtAny => 'You can leave at any time. Your profile will no longer appear, and you will keep your coins.';

  @override
  String get signInToJoinThe => 'Sign in to join the community.';

  @override
  String get yourSessionHasExpiredSign => 'Your session has expired. Sign in again.';

  @override
  String get tooManyAttemptsWaitA => 'Too many attempts. Wait a moment and try again.';

  @override
  String get thisProfileIsNoLonger => 'This profile is no longer available.';

  @override
  String get participationSuspended => 'Participation suspended.';

  @override
  String get acceptTheRulesToJoin => 'Accept the rules to join the community.';

  @override
  String get updateTheAppToRead => 'Update the app to read and accept the current rules.';

  @override
  String get yourDisplayNameCannotBe => 'Your display name cannot be used in the community. Choose the generated identity or change your name in Profile.';

  @override
  String get theCommunityIsCurrentlyUnavailable => 'The community is currently unavailable.';

  @override
  String get leaveTheCommunity75 => 'Leave the community?';

  @override
  String get yourProfileWillBeRemoved => 'Your profile will be removed from the rankings and your shared photo will be deleted. You will keep your coins and XP.';

  @override
  String get leave => 'Leave';

  @override
  String couldNotConfirmThatYou(Object arg1) {
    return 'Could not confirm that you left. $arg1';
  }

  @override
  String get yourParticipationWasSuspendedBy => 'Your participation was suspended by moderators.';

  @override
  String get youAreNotAMember => 'You are not a member of the community.';

  @override
  String get weekly82 => 'Weekly';

  @override
  String get allTime => 'All time';

  @override
  String get rankings => 'Rankings';

  @override
  String get youGotHereFirstNew => 'You got here first. New participants will appear here.';

  @override
  String get showMore => 'Show more';

  @override
  String get yourRank => 'Your rank';

  @override
  String get resetsOnMondayAtUtc => 'Resets on Monday at 00:00 UTC.';

  @override
  String get allXpEarnedSoFar => 'All XP earned so far. Purchases do not reduce XP.';

  @override
  String get blockParticipant => 'Block participant?';

  @override
  String get neitherOfYouWillSee => 'Neither of you will see the other’s profile or appear in the other’s rankings.';

  @override
  String get block => 'Block';

  @override
  String get participantBlocked => 'Participant blocked.';

  @override
  String get reportSentForReview => 'Report sent for review.';

  @override
  String get backToTheCommunity => 'Back to the community';

  @override
  String get publicProfile => 'Public profile';

  @override
  String get reportParticipant => 'Report participant';

  @override
  String get impersonation => 'Impersonation';

  @override
  String get inappropriateName => 'Inappropriate name';

  @override
  String get inappropriatePhoto => 'Inappropriate photo';

  @override
  String get possiblyUnderage => 'Possibly underage';

  @override
  String get spamOrAbuse => 'Spam or abuse';

  @override
  String get report => 'Report';

  @override
  String get participantSPhoto => 'Participant’s photo';

  @override
  String get communityMember => 'Community member';

  @override
  String get penguinCompanion => 'Penguin companion';

  @override
  String get loadingProfile => 'Loading profile';

  @override
  String get weeklyXp => 'Weekly XP';

  @override
  String get totalXp => 'Total XP';

  @override
  String get thisWeek => 'This week';

  @override
  String get allTime112 => 'All time';

  @override
  String get equippedItem => 'Equipped item';

  @override
  String get equippedItems => 'Equipped items';

  @override
  String get yourBreaksAndTriggers => 'Your breaks and triggers';

  @override
  String get yourTriggersLastDays => 'Your triggers • last 7 days';

  @override
  String outOfArgEntriesWith(Object arg1) {
    return 'Out of $arg1 entries with a trigger.';
  }

  @override
  String argWasYourMostFrequent(Object arg1) {
    return '$arg1 was your most frequent trigger in the last 7 days.';
  }

  @override
  String yourCravingEasedInArg(Object arg1, Object arg2) {
    return 'Your craving eased in $arg1 of your last $arg2 breaks.';
  }

  @override
  String get breaksWithBeforeAndAfter => 'Breaks with before and after ratings in the last 30 days.';

  @override
  String get mild => 'Mild';

  @override
  String get moderate => 'Moderate';

  @override
  String get strong => 'Strong';

  @override
  String get boredom => 'Boredom';

  @override
  String get anxiety => 'Anxiety';

  @override
  String get stress => 'Stress';

  @override
  String get afterEating => 'After eating';

  @override
  String get withFriends => 'With friends';

  @override
  String get workOrStudy => 'Work or study';

  @override
  String get habit => 'Habit';

  @override
  String get other => 'Other';

  @override
  String get skip => 'Skip';

  @override
  String get yourPuffWasLoggedCould => 'Your puff was logged. Could not save the trigger.';

  @override
  String get yourPuffIsSavedTry => 'Your puff is saved. Try the trigger again or skip.';

  @override
  String get whatTriggeredItThisTime => 'What triggered it this time?';

  @override
  String get yourCravingEased => 'Your craving eased.';

  @override
  String get couldNotSaveTryAgain => 'Could not save. Try again.';

  @override
  String get howDoYouFeelNow => 'How do you feel now?';

  @override
  String get breakComplete => 'Break complete';

  @override
  String get trySavingTheBreakAgain => 'Try saving the break again';

  @override
  String balanceArgCoinsPlusArg(Object arg1, Object arg2) {
    return 'Balance: $arg1 coins. Plus $arg2 coins.';
  }

  @override
  String balanceArgCoins(Object arg1) {
    return 'Balance: $arg1 coins';
  }

  @override
  String get customizeYourPenguin => 'Customize your penguin';

  @override
  String get dailyMissions => 'Daily missions';

  @override
  String get loadingMissions => 'Loading missions';

  @override
  String get refreshMissions => 'Refresh missions';

  @override
  String get solveAPuzzle => 'Solve a puzzle';

  @override
  String get completeABreak => 'Complete a break';

  @override
  String get doBothActivities => 'Do both activities';

  @override
  String get showingTheLastConfirmedProgress => 'Showing the last confirmed progress.';

  @override
  String get complete => 'Complete';

  @override
  String get myPenguin => 'My penguin';

  @override
  String get signInToOpenThe => 'Sign in to open the shop and wardrobe.';

  @override
  String get head => 'Head';

  @override
  String get face => 'Face';

  @override
  String get neck => 'Neck';

  @override
  String get beard => 'Beard';

  @override
  String buyArg(Object arg1) {
    return 'Buy $arg1?';
  }

  @override
  String thisCostsArgCoinsThe(Object arg1) {
    return 'This costs $arg1 coins. The item will be added to your wardrobe.';
  }

  @override
  String get confirmPurchase => 'Confirm purchase';

  @override
  String get itemAddedToYourWardrobe => 'Item added to your wardrobe.';

  @override
  String get couldNotFinishRefreshBefore => 'Could not finish. Refresh before trying again.';

  @override
  String get itemRemoved => 'Item removed.';

  @override
  String get itemEquipped => 'Item equipped.';

  @override
  String get shop => 'Shop';

  @override
  String get wardrobe => 'Wardrobe';

  @override
  String get refreshingAccessories => 'Refreshing accessories';

  @override
  String get sessionUnavailableCheckThatYou => 'Session unavailable. Check that you are signed in.';

  @override
  String get connectionUnavailableRefreshToBuy => 'Connection unavailable. Refresh to buy or equip items.';

  @override
  String get couldNotRefreshYourItems => 'Could not refresh your items.';

  @override
  String get theShopHasNoAccessories => 'The shop has no accessories yet.';

  @override
  String get yourWardrobeIsEmptyTry => 'Your wardrobe is empty. Try an item in the shop.';

  @override
  String get youDoNotHaveEnough => 'You do not have enough coins for this item.';

  @override
  String get thePriceChangedCheckThe => 'The price changed. Check the updated price.';

  @override
  String get thisItemIsNoLonger => 'This item is no longer in the shop.';

  @override
  String get thisItemIsAlreadyIn => 'This item is already in your wardrobe.';

  @override
  String get yourPenguinIsAlreadyWearing => 'Your penguin is already wearing this combination.';

  @override
  String get yourSessionChangedCheckYour => 'Your session changed. Check your account.';

  @override
  String get noConnectionToConfirmRefresh => 'No connection to confirm. Refresh to check.';

  @override
  String get couldNotFinishRefreshAnd => 'Could not finish. Refresh and try again.';

  @override
  String get balanceUnavailable => 'Balance unavailable';

  @override
  String get tapAnItemToTry => 'Tap an item to try it on';

  @override
  String get equipped => 'Equipped';

  @override
  String get updateTheApp => 'Update the app';

  @override
  String get inWardrobe => 'In wardrobe';

  @override
  String get coinShort => '1 coin short';

  @override
  String argCoinsShort(Object arg1) {
    return '$arg1 coins short';
  }

  @override
  String get remove => 'Remove';

  @override
  String get equip => 'Equip';

  @override
  String get buy => 'Buy';

  @override
  String get closeSelection => 'Close selection';

  @override
  String get owned => 'Owned';

  @override
  String get refresh => 'Refresh';

  @override
  String get syncingYourJourney => 'Syncing your journey…';

  @override
  String get syncNow => 'Sync now';

  @override
  String get restoreAndSyncYourJourney => 'Restore and sync your journey';

  @override
  String get turnOnJourneySync => 'Turn on journey sync';

  @override
  String get syncYourJourney => 'Sync your journey?';

  @override
  String get yourSupabaseAccountWillStore => 'Your Supabase account will store targets, spending estimates, usage and times, vape-free time, activities and results, appearance, avatar, and sound. Reasons, triggers, and craving ratings stay on this device.\n\nEntries from different devices are added together. The first target saved to your account is used. If you pause syncing, uploaded data stays in your account and local changes wait until syncing resumes.';

  @override
  String get turnOn => 'Turn on';

  @override
  String get syncPendingYourLocalData => 'Sync pending. Your local data is available. We will try again.';

  @override
  String get couldNotTurnOnSync => 'Could not turn on sync. Try again.';

  @override
  String get noJourneyWasFoundYou => 'No journey was found. You can start below.';

  @override
  String get journeySynced => 'Journey synced.';

  @override
  String get pauseOnThisDevice => 'Pause on this device';

  @override
  String get puzzle => 'Puzzle';

  @override
  String get breathing => 'Breathing';

  @override
  String get duringTheGuidedBreakThe => 'During the guided break, the circle helps you follow your breathing. Try it at your own pace.';

  @override
  String get atYourOwnPace => 'At your own pace';

  @override
  String get wellDone => 'Well done';

  @override
  String get breatheIn240 => 'Breathe in';

  @override
  String get breatheOut241 => 'Breathe out';

  @override
  String get replayPreview => 'Replay preview';

  @override
  String get pathCompleteInYourJourney => 'Path complete! In your journey, you can move on to another challenge whenever you like.';

  @override
  String get turnTheMiddlePieceTo => 'Turn the middle piece to connect the arrows. In your journey, there is always another level, with no time limit.';

  @override
  String get optionalPreviewItDoesNot => 'Optional preview. It does not log an activity or award coins.';

  @override
  String solvingAPuzzleEarnsArg(Object arg1) {
    return 'Solving a puzzle earns $arg1 coins in today’s mission.';
  }

  @override
  String get solvePuzzlesAndTakeBreaks => 'Solve puzzles and take breaks to earn coins for accessories.';

  @override
  String get feelFreeToTryThings => 'Feel free to try things out in this preview.';

  @override
  String get yourDailyTarget => 'Your daily target';

  @override
  String get yourVapeFreeTime => 'Your vape-free time';

  @override
  String aimForArgFewerPuffs(Object arg1) {
    return 'Aim for $arg1 fewer puffs per day.';
  }

  @override
  String get adjustThePuffLimitBelow => 'Adjust the puff limit below.';

  @override
  String get whenYouFinish => 'When you finish';

  @override
  String get yourTimerStartsWhenYou => 'Your timer starts when you finish setup. Your history is kept, even if you restart.';

  @override
  String get noticingWhenYouVapeIs => 'Noticing when you vape is one step toward taking back control of your choices.';

  @override
  String get ifYouWantToTrack => 'If you want to track spending, return to the usage step and enter the cost of a purchase.';

  @override
  String get seeHowMuchVapingCosts => 'See how much vaping costs you each month.';

  @override
  String get whenACravingHitsThink => 'When a craving hits, think of the people you want close to you.';

  @override
  String get setAsideAMomentIn => 'Set aside a moment in your day to take care of yourself.';

  @override
  String get useTodaySEstimateAs => 'Use today’s estimate as a starting point for tracking your progress.';

  @override
  String get logWhenYouVapeTo => 'Log when you vape to see where it fits into your routine.';

  @override
  String get trackYourEstimatedSpendingIn => 'Track your estimated spending in the Progress tab.';

  @override
  String get useYourEntriesToSee => 'Use your entries to see how your usage changes over time.';

  @override
  String get spendYourBreakDoingSomething => 'Spend your break doing something with someone you want close to you.';

  @override
  String get takeABreakDuringThe => 'Take a break during the day to notice how you feel.';

  @override
  String get useYourEntriesToFollow => 'Use your entries to follow small changes over time.';

  @override
  String get takeItOneStepAt => 'Take it one step at a time as you cut down or quit vaping, with support when cravings come up.';

  @override
  String get letSAdjustYourTracking => 'Let’s adjust your tracking to what you want to do now.';

  @override
  String get aPenguinOfYourOwn => 'A penguin of your own';

  @override
  String get tryAccessoriesOnYourJourney => 'Try accessories on your journey companion.';

  @override
  String argThisHelpsSetYour(Object arg1) {
    return '$arg1 This helps set your starting point.';
  }

  @override
  String get whatMotivatesYouMost => 'What motivates you most?';

  @override
  String get chooseTheReasonYouWant => 'Choose the reason you want to include in your plan.';

  @override
  String get havingMoreFreedom => 'Having more freedom';

  @override
  String get takingCareOfMyWell => 'Taking care of my well-being';

  @override
  String get spendingLess => 'Spending less';

  @override
  String get beingThereForThePeople => 'Being there for the people I love';

  @override
  String get optionalYourAnswerStaysOn => 'Optional. Your answer stays on this device until you finish.';

  @override
  String get whatHelpsWhenACraving => 'What helps when a craving hits?';

  @override
  String get tryBothOptionsAndLeave => 'Try both options and leave open the one you want to try first.';

  @override
  String yourCurrentEstimatedSpendingOver(Object arg1) {
    return 'Your current estimated spending over 30 days is $arg1.';
  }

  @override
  String get yourPlanToCutDown => 'Your plan to cut down';

  @override
  String get yourPlanToQuitVaping => 'Your plan to quit vaping';

  @override
  String argPuffsPerDay(Object arg1) {
    return '$arg1 puffs per day';
  }

  @override
  String get timerStartsToday => 'Timer starts today';

  @override
  String get logPuffsInTodayAnd => 'Log puffs in Today and track your usage against your target.';

  @override
  String get trackYourVapeFreeTime => 'Track your vape-free time and entries in the Progress tab.';

  @override
  String get optionalCommunity => 'Optional community';

  @override
  String get xpRankingsForPeopleAged => 'XP rankings for people aged 18 and over. Join if you want and choose a neutral name. Your entries stay private.';

  @override
  String stepArgOfArg(Object arg1, Object arg2) {
    return 'Step $arg1 of $arg2';
  }

  @override
  String get couldNotSaveThisStep => 'Could not save this step on your device.';

  @override
  String get checkPricesAndTermsBefore => 'Check prices and terms before you decide. Saving your plan does not charge you.';

  @override
  String get saveMyPlanAndSee => 'Save my plan and see subscriptions';

  @override
  String get skipQuestion => 'Skip question';

  @override
  String get breathingForYourFirstBreak => 'Breathing for your first break';

  @override
  String get pathsForYourFirstBreak => 'Paths for your first break';

  @override
  String get openTheGuidedBreakIn => 'Open the guided break in Today. Puzzles are there too if you want a change of focus.';

  @override
  String get openPathsInTodayYou => 'Open Paths in Today. You can play new challenges whenever you like.';

  @override
  String get missionsThatEarnAccessories => 'Missions that earn accessories';

  @override
  String get earnCoinsFromPuzzlesAnd => 'Earn coins from puzzles and breaks. Pick new items for your penguin.';

  @override
  String get fullAccess => 'Full access';

  @override
  String get planCurrentlyUnavailable => 'Plan currently unavailable';

  @override
  String get theStoreHasNotConfirmed => 'The store has not confirmed active access yet. Wait for confirmation or try restoring your purchases.';

  @override
  String get purchaseCanceledNothingChanged => 'Purchase canceled. Nothing changed.';

  @override
  String get couldNotCompleteThePurchase => 'Could not complete the purchase. Try again.';

  @override
  String startArg(Object arg1) {
    return 'Start $arg1';
  }

  @override
  String get subscribe => 'Subscribe';

  @override
  String get subscriptionsUnavailable => 'Subscriptions unavailable';

  @override
  String get yourSubscriptionRenewsAutomaticallyCancel => 'Your subscription renews automatically. Cancel anytime in your store settings.';

  @override
  String get privacy => 'Privacy';

  @override
  String get termsOfUse => 'Terms of use';

  @override
  String get couldNotLoadPlansTry => 'Could not load plans. Try again';

  @override
  String get settings => 'Settings';

  @override
  String get shopAndWardrobe => 'Shop and wardrobe';

  @override
  String get myJourney => 'My journey';

  @override
  String get monthlyRecaps => 'Monthly recaps';

  @override
  String get yourMonthOneStepAt => 'Your month, one step at a time';

  @override
  String get yourHabitsDays => 'YOUR HABITS · 7 DAYS';

  @override
  String get howWeCalculateYourHabits => 'How we calculate your habits';

  @override
  String get aLookAtYourJourney => 'A look at your journey';

  @override
  String get weUseTheLastFull => 'We use the last 7 full days and exclude today. If you are cutting down, 70% comes from progress between your starting estimate and daily target, and 30% from days within target. If you are quitting, 70% comes from logged vape-free time and 30% from full days in your streak.\n\nAt least 3 days of data are needed. Missing days do not count as zero. Stages reflect recent habits and can change without erasing milestones. This is not a health assessment.';

  @override
  String get gotIt => 'Got it';

  @override
  String get eachDayHelpsRevealYour => 'Each day helps reveal your habits.';

  @override
  String get oneStepAtATime => 'One step at a time. Keep going at your own pace.';

  @override
  String get yourJourneyContinuesOneDay => 'Your journey continues. One day at a time.';

  @override
  String recentHabitsArg(Object arg1) {
    return 'Recent habits: $arg1';
  }

  @override
  String get waitingForThreeFullDays => 'Waiting for three full days of data';

  @override
  String argOfDaysWithData(Object arg1, Object arg2) {
    return '$arg1 of 7 days with data$arg2';
  }

  @override
  String argOfDaysToReveal(Object arg1) {
    return '$arg1 of 3 days to reveal your habits';
  }

  @override
  String get waitAMomentAndTry => 'Wait a moment and try again.';

  @override
  String get logged => 'Logged';

  @override
  String get couldNotLogThisEntry => 'Could not log this entry. Try again.';

  @override
  String get logPuff => 'Log puff';

  @override
  String get logAPuffNow => 'Log a puff now?';

  @override
  String get thisEntryWillBeAdded => 'This entry will be added to your journey today.';

  @override
  String get yourMonthIsUnderway => 'Your month is underway';

  @override
  String get yourFirstRecapAppearsAt => 'Your first recap appears at the end of a month with entries.';

  @override
  String get reviewMyMonth => 'Review my month';

  @override
  String yourArgOnDesvape(Object arg1) {
    return 'Your $arg1 on DesVape';
  }

  @override
  String get oneStepAtATime375 => 'One step\nat a time';

  @override
  String get aStoryToldThroughYour => 'A story told through your entries.';

  @override
  String get puffsLogged => 'Puffs logged';

  @override
  String argArgDaysWithoutData(Object arg1, Object arg2) {
    return '$arg1 $arg2. Days without data do not count as zero.';
  }

  @override
  String get loggedDailyAverage => 'Logged daily average';

  @override
  String get comparedWithThePreviousMonth => 'Compared with the previous month when every day in both months has entries.';

  @override
  String get breaksYouConfirmed => 'Breaks you confirmed.';

  @override
  String get bestStreakThisMonth => 'Best streak this month';

  @override
  String timeWithinThisMonthAll(Object arg1) {
    return 'Time within this month. All-time total: $arg1.';
  }

  @override
  String get consistencyThisMonth => 'Consistency this month';

  @override
  String get yourLongestStreakOfLogged => 'Your longest streak of logged days within target.';

  @override
  String get timeWithTheMostEntries => 'Time with the most entries';

  @override
  String get aTimeToNoticeWithout => 'A time to notice, without putting pressure on yourself.';

  @override
  String argStartsHere(Object arg1) {
    return '$arg1 starts here.';
  }

  @override
  String get oneStepAtATime394 => 'One step\nat a time.';

  @override
  String get whatYouWentThroughIs => 'What you went through is part of your journey.';

  @override
  String get shareMyMonth => 'Share my month';

  @override
  String get previewSocialSharingIsNot => 'Preview • social sharing is not yet available';

  @override
  String myArg(Object arg1) {
    return 'My $arg1';
  }

  @override
  String argMyBestStreak(Object arg1) {
    return '$arg1\nMy best streak';
  }

  @override
  String argArgOfConsistency(Object arg1, Object arg2) {
    return '$arg1 $arg2 of consistency';
  }

  @override
  String get oneStepAtATime401 => 'One step at a time.';

  @override
  String get off => 'Off';

  @override
  String argPerDay(Object arg1) {
    return '$arg1 per day';
  }

  @override
  String get remindersAtAmPmAnd => 'Reminders at 9 am, 3 pm, and/or 8 pm, depending on frequency. No pressure.';

  @override
  String get notificationsWereNotAuthorizedYou => 'Notifications were not authorized. You can enable them in system settings.';

  @override
  String get openSettingsDesvapeNotifications => 'Open Settings → DesVape → Notifications.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get account => 'Account';

  @override
  String signInMethodArg(Object arg1) {
    return 'Sign-in method: $arg1';
  }

  @override
  String get changePassword => 'Change password';

  @override
  String get weSentYouALink => 'We sent you a link to set a new password.';

  @override
  String get couldNotSend => 'Could not send';

  @override
  String get notifications => 'Notifications';

  @override
  String get mascotAndExperience => 'Mascot and experience';

  @override
  String get subscription => 'Subscription';

  @override
  String get desvapeAccessActive => 'DesVape • access active';

  @override
  String get subscriptionNotYetVerified => 'Subscription not yet verified';

  @override
  String get seePlans => 'See plans';

  @override
  String get yourSubscriptionIsActive => 'Your subscription is active.';

  @override
  String get noActiveSubscriptionWasFound => 'No active subscription was found for this account.';

  @override
  String get couldNotVerifyYourPurchases => 'Could not verify your purchases. Check your connection and try again. No purchases were changed.';

  @override
  String get manageSubscriptionInTheStore => 'Manage subscription in the store';

  @override
  String get privacyAndData => 'Privacy and data';

  @override
  String get whereIsMyDataStored => 'Where is my data stored?';

  @override
  String get yourData => 'Your data';

  @override
  String get yourJourneyIsKeptSeparate => 'Your journey is kept separate by account. If you turn on sync, targets, estimated spending, usage and times, vape-free time, activities, results, appearance, avatar, and sound are stored in Supabase. Reasons, triggers, and craving ratings stay on this device. Supabase manages your email, session, name, and private photo.';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get exportData => 'Export data';

  @override
  String get comingInAFutureUpdate => 'Coming in a future update';

  @override
  String get about => 'About';

  @override
  String get support => 'Support';

  @override
  String get language => 'Language';

  @override
  String get alcohol => 'Alcohol';

  @override
  String coinCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString coins',
      one: '1 coin',
    );
    return '$_temp0';
  }

  @override
  String participantCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString participants',
      one: '1 participant',
    );
    return '$_temp0';
  }

  @override
  String penguinAlias(String code) {
    return 'Penguin $code';
  }

  @override
  String get progressFirstSteps => 'First steps';

  @override
  String get progressFindingPace => 'Finding your pace';

  @override
  String get progressConsistency => 'Building consistency';

  @override
  String get progressSteady => 'Steady pace';

  @override
  String get progressGettingStarted => 'Your journey is just beginning';

  @override
  String progressNextStage(String stage) {
    return ' · Next: $stage';
  }

  @override
  String get billingMonth => 'month';

  @override
  String get billingThreeMonths => '3 months';

  @override
  String freeWeeks(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString free weeks',
      one: '1 free week',
    );
    return '$_temp0';
  }

  @override
  String freeMonths(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString free months',
      one: '1 free month',
    );
    return '$_temp0';
  }

  @override
  String freeYears(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString free years',
      one: '1 free year',
    );
    return '$_temp0';
  }

  @override
  String recapDayCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString days with entries',
      one: '1 day with an entry',
    );
    return '$_temp0';
  }

  @override
  String recapConsistency(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString days of consistency',
      one: '1 day of consistency',
    );
    return '$_temp0';
  }

  @override
  String get reminderChannel => 'Break reminders';

  @override
  String get reminderMorning1 => 'A new day, at your own pace. Where could you take your first break?';

  @override
  String get reminderMorning2 => 'Your reason is still with you. Take a moment to remember it.';

  @override
  String get reminderMorning3 => 'How about a short break before your next puff?';

  @override
  String get reminderMorning4 => 'You do not have to figure out the whole day. Focus on your next step.';

  @override
  String get reminderMorning5 => 'Keep an activity ready for when a craving comes up.';

  @override
  String get reminderAfternoon1 => 'There is room for a break in the middle of the day. Want to breathe for a minute?';

  @override
  String get reminderAfternoon2 => 'If a craving comes up, a quick activity can help shift your focus.';

  @override
  String get reminderAfternoon3 => 'How is your afternoon going? Log how it went, without pressure.';

  @override
  String get reminderAfternoon4 => 'Your next step can be small. Choose what helps right now.';

  @override
  String get reminderAfternoon5 => 'Want a change of focus? There is a quick game waiting for you.';

  @override
  String get reminderEvening1 => 'Before the day ends, think of a break that made a difference.';

  @override
  String get reminderEvening2 => 'If today was hard, your journey continues. One step at a time.';

  @override
  String get reminderEvening3 => 'Having a craving? You can revisit your reasons and take a break.';

  @override
  String get reminderEvening4 => 'Take a quiet moment to look back at today’s progress.';

  @override
  String get reminderEvening5 => 'You do not have to do everything now. Pick a short break for tonight.';

  @override
  String get accessoryPinkBeanie => 'Pink beanie';

  @override
  String get accessorySunglasses => 'Sunglasses';

  @override
  String get accessoryScarf => 'Scarf';

  @override
  String get accessoryLilacBeanie => 'Lilac beanie';

  @override
  String get accessoryBlueCap => 'Blue cap';

  @override
  String get accessoryDuckHat => 'Duck hat';

  @override
  String get accessoryPinkBow => 'Pink bow';

  @override
  String get accessoryGoldCrown => 'Gold crown';

  @override
  String get accessoryHeartGlasses => 'Heart-shaped glasses';

  @override
  String get accessoryRoundGlasses => 'Round glasses';

  @override
  String get accessoryPinkScarf => 'Pink scarf';

  @override
  String get accessoryLilacScarf => 'Lilac scarf';

  @override
  String get accessoryBowTie => 'Bow tie';

  @override
  String get accessoryHeartNecklace => 'Heart necklace';

  @override
  String get accessoryRainbowScarf => 'Rainbow scarf';

  @override
  String get accessoryMirroredGlasses => 'Mirrored sports glasses';

  @override
  String get accessorySportGlasses => 'Sports glasses';

  @override
  String get accessoryGoldChain => 'Gold chain';

  @override
  String get accessorySilverChain => 'Silver chain';

  @override
  String get accessoryBlackFlatCap => 'Black flat-brim cap';

  @override
  String get accessoryRedBackwardCap => 'Red backwards cap';

  @override
  String get accessoryBrazilBucketHat => 'Green and yellow bucket hat';

  @override
  String get accessoryBlackBeanie => 'Black beanie';

  @override
  String get accessoryDarkPlaidScarf => 'Dark plaid scarf';

  @override
  String get accessorySantaHat => 'Santa hat';

  @override
  String get accessoryReindeerAntlers => 'Reindeer antlers';

  @override
  String get accessoryCowboyHat => 'Cowboy hat';

  @override
  String get accessoryGamerHeadset => 'Gaming headset';

  @override
  String get accessoryFuturisticVisor => 'Futuristic visor';

  @override
  String get accessoryWizardHat => 'Wizard hat';

  @override
  String get accessoryIcedChain => 'Gem-set chain';

  @override
  String get accessorySpaceHelmet => 'Space helmet';

  @override
  String get accessorySantaBeard => 'Santa beard';

  @override
  String recapRecordedSummary(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString days with entries',
      one: '1 day with an entry',
    );
    return '$_temp0. Days without data do not count as zero.';
  }

  @override
  String missionProgress(int steps, int target) {
    final intl.NumberFormat stepsNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String stepsString = stepsNumberFormat.format(steps);
    final intl.NumberFormat targetNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return '$stepsString of $targetString';
  }

  @override
  String get recapLower => 'lower';

  @override
  String get recapHigher => 'higher';

  @override
  String get authenticatedAccount => 'authenticated account';

  @override
  String addedCoins(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString coins',
      one: '1 coin',
    );
    return '+$_temp0';
  }

  @override
  String previewPuffCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString puffs',
      one: '1 puff',
    );
    return '$_temp0';
  }

  @override
  String get signInSeparator => 'or';

  @override
  String communityRank(int position) {
    final intl.NumberFormat positionNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String positionString = positionNumberFormat.format(position);

    return '#$positionString';
  }

  @override
  String communityXp(int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String xpString = xpNumberFormat.format(xp);

    return '$xpString XP';
  }
}
