import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('pt'),
    Locale('pt', 'BR'),
  ];

  /// No description provided for @appName.
  ///
  /// In pt_BR, this message translates to:
  /// **'DesVape'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In pt_BR, this message translates to:
  /// **'Um passo de cada vez, no seu ritmo.'**
  String get tagline;

  /// No description provided for @todayTab.
  ///
  /// In pt_BR, this message translates to:
  /// **'Hoje'**
  String get todayTab;

  /// No description provided for @progressTab.
  ///
  /// In pt_BR, this message translates to:
  /// **'Progresso'**
  String get progressTab;

  /// No description provided for @profileTab.
  ///
  /// In pt_BR, this message translates to:
  /// **'Perfil'**
  String get profileTab;

  /// No description provided for @todayTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu espaço para recomeçar'**
  String get todayTitle;

  /// No description provided for @todaySubtitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Pequenos passos também contam. Este espaço está sendo preparado para você.'**
  String get todaySubtitle;

  /// No description provided for @previewLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'Prévia · em construção'**
  String get previewLabel;

  /// No description provided for @progressTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Progresso'**
  String get progressTitle;

  /// No description provided for @progressDescription.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu caminho poderá ser acompanhado por aqui.'**
  String get progressDescription;

  /// No description provided for @goalTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Meta de hoje'**
  String get goalTitle;

  /// No description provided for @goalDescription.
  ///
  /// In pt_BR, this message translates to:
  /// **'Um espaço para metas que respeitem seu ritmo.'**
  String get goalDescription;

  /// No description provided for @timeTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Tempo sem vape'**
  String get timeTitle;

  /// No description provided for @timeDescription.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu tempo será mostrado aqui quando você começar.'**
  String get timeDescription;

  /// No description provided for @cravingTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Estou com vontade agora'**
  String get cravingTitle;

  /// No description provided for @cravingDescription.
  ///
  /// In pt_BR, this message translates to:
  /// **'Em breve, pequenas atividades para fazer uma pausa.'**
  String get cravingDescription;

  /// No description provided for @progressPageTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Cada passo tem seu valor'**
  String get progressPageTitle;

  /// No description provided for @progressPageDescription.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu histórico e suas conquistas terão espaço aqui. Ainda não há registros nesta versão.'**
  String get progressPageDescription;

  /// No description provided for @profilePageTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Do seu jeito'**
  String get profilePageTitle;

  /// No description provided for @profilePageDescription.
  ///
  /// In pt_BR, this message translates to:
  /// **'Suas preferências ficarão aqui. Esta versão funciona offline e não precisa de conta.'**
  String get profilePageDescription;

  /// No description provided for @adultNotice.
  ///
  /// In pt_BR, this message translates to:
  /// **'Para pessoas com 18 anos ou mais.'**
  String get adultNotice;

  /// No description provided for @productNotice.
  ///
  /// In pt_BR, this message translates to:
  /// **'O DesVape não oferece diagnóstico nem tratamento médico.'**
  String get productNotice;

  /// No description provided for @notFoundTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Página não encontrada'**
  String get notFoundTitle;

  /// No description provided for @backToToday.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ir para Hoje'**
  String get backToToday;

  /// No description provided for @loadRetry.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível abrir seus dados. Tentar novamente'**
  String get loadRetry;

  /// No description provided for @saveError.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível salvar. Seus registros anteriores continuam aqui. Tente novamente.'**
  String get saveError;

  /// No description provided for @saving.
  ///
  /// In pt_BR, this message translates to:
  /// **'Salvando…'**
  String get saving;

  /// No description provided for @welcomeTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu ritmo. Seu progresso.'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In pt_BR, this message translates to:
  /// **'Reduza ou pare de vapear acompanhando seu progresso de forma simples.'**
  String get welcomeBody;

  /// No description provided for @startButton.
  ///
  /// In pt_BR, this message translates to:
  /// **'Começar'**
  String get startButton;

  /// No description provided for @continueButton.
  ///
  /// In pt_BR, this message translates to:
  /// **'Continuar'**
  String get continueButton;

  /// No description provided for @backButton.
  ///
  /// In pt_BR, this message translates to:
  /// **'Voltar'**
  String get backButton;

  /// No description provided for @goalQuestion.
  ///
  /// In pt_BR, this message translates to:
  /// **'Qual é seu objetivo agora?'**
  String get goalQuestion;

  /// No description provided for @quitGoal.
  ///
  /// In pt_BR, this message translates to:
  /// **'Quero parar'**
  String get quitGoal;

  /// No description provided for @reduceGoal.
  ///
  /// In pt_BR, this message translates to:
  /// **'Quero reduzir'**
  String get reduceGoal;

  /// No description provided for @quitExplanation.
  ///
  /// In pt_BR, this message translates to:
  /// **'Acompanhe seu tempo sem vape e suas conquistas.'**
  String get quitExplanation;

  /// No description provided for @reduceExplanation.
  ///
  /// In pt_BR, this message translates to:
  /// **'Defina metas menores e reduza aos poucos.'**
  String get reduceExplanation;

  /// No description provided for @consumptionQuestion.
  ///
  /// In pt_BR, this message translates to:
  /// **'Como é seu uso hoje?'**
  String get consumptionQuestion;

  /// No description provided for @estimateHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Uma estimativa já é suficiente.'**
  String get estimateHint;

  /// No description provided for @puffsPerDay.
  ///
  /// In pt_BR, this message translates to:
  /// **'Puffs aproximados por dia'**
  String get puffsPerDay;

  /// No description provided for @spendPerPurchase.
  ///
  /// In pt_BR, this message translates to:
  /// **'Gasto aproximado por compra ou troca'**
  String get spendPerPurchase;

  /// No description provided for @purchaseFrequency.
  ///
  /// In pt_BR, this message translates to:
  /// **'Frequência de compra ou troca'**
  String get purchaseFrequency;

  /// No description provided for @weekly.
  ///
  /// In pt_BR, this message translates to:
  /// **'A cada 7 dias'**
  String get weekly;

  /// No description provided for @fortnightly.
  ///
  /// In pt_BR, this message translates to:
  /// **'A cada 14 dias'**
  String get fortnightly;

  /// No description provided for @monthly.
  ///
  /// In pt_BR, this message translates to:
  /// **'A cada 30 dias'**
  String get monthly;

  /// No description provided for @invalidPuffs.
  ///
  /// In pt_BR, this message translates to:
  /// **'Informe um número inteiro entre 1 e 100.000.'**
  String get invalidPuffs;

  /// No description provided for @invalidSpend.
  ///
  /// In pt_BR, this message translates to:
  /// **'Informe um valor de 0 a 1.000.000,00, sem separador de milhar.'**
  String get invalidSpend;

  /// No description provided for @startQuestion.
  ///
  /// In pt_BR, this message translates to:
  /// **'Quando você quer começar?'**
  String get startQuestion;

  /// No description provided for @targetQuestion.
  ///
  /// In pt_BR, this message translates to:
  /// **'Qual meta inicial parece realista?'**
  String get targetQuestion;

  /// No description provided for @startNow.
  ///
  /// In pt_BR, this message translates to:
  /// **'Agora'**
  String get startNow;

  /// No description provided for @startNowHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'O contador começa ao concluir este resumo.'**
  String get startNowHint;

  /// No description provided for @chooseDate.
  ///
  /// In pt_BR, this message translates to:
  /// **'Escolher uma data'**
  String get chooseDate;

  /// No description provided for @futureDateHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Escolha um dia futuro para começar.'**
  String get futureDateHint;

  /// No description provided for @targetHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sugerimos cerca de 20% a menos. Ajuste para o que parece possível para você.'**
  String get targetHint;

  /// No description provided for @dailyTarget.
  ///
  /// In pt_BR, this message translates to:
  /// **'Meta máxima de puffs por dia'**
  String get dailyTarget;

  /// No description provided for @invalidTarget.
  ///
  /// In pt_BR, this message translates to:
  /// **'Escolha uma meta entre 1 e seu consumo inicial.'**
  String get invalidTarget;

  /// No description provided for @summaryTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu ponto de partida'**
  String get summaryTitle;

  /// No description provided for @startJourney.
  ///
  /// In pt_BR, this message translates to:
  /// **'Começar minha jornada'**
  String get startJourney;

  /// No description provided for @summaryPuffs.
  ///
  /// In pt_BR, this message translates to:
  /// **'Consumo inicial: {value} puffs/dia'**
  String summaryPuffs(String value);

  /// No description provided for @summaryTarget.
  ///
  /// In pt_BR, this message translates to:
  /// **'Meta inicial: {value} puffs/dia'**
  String summaryTarget(String value);

  /// No description provided for @summarySpend.
  ///
  /// In pt_BR, this message translates to:
  /// **'Gasto estimado: {amount} · {period}'**
  String summarySpend(String amount, String period);

  /// No description provided for @summaryDate.
  ///
  /// In pt_BR, this message translates to:
  /// **'Início: {date}'**
  String summaryDate(String date);

  /// No description provided for @onboardingStep.
  ///
  /// In pt_BR, this message translates to:
  /// **'Etapa {step} de 5'**
  String onboardingStep(int step);

  /// No description provided for @todayHeading.
  ///
  /// In pt_BR, this message translates to:
  /// **'Hoje, no seu ritmo'**
  String get todayHeading;

  /// No description provided for @puffCounter.
  ///
  /// In pt_BR, this message translates to:
  /// **'{count} / {target} puffs'**
  String puffCounter(int count, int target);

  /// No description provided for @remainingPuffs.
  ///
  /// In pt_BR, this message translates to:
  /// **'{count} puffs restantes para sua meta de hoje.'**
  String remainingPuffs(int count);

  /// No description provided for @overTarget.
  ///
  /// In pt_BR, this message translates to:
  /// **'Hoje passou da meta. Amanhã você continua.'**
  String get overTarget;

  /// No description provided for @baselineComparison.
  ///
  /// In pt_BR, this message translates to:
  /// **'O registro de hoje equivale a {percent}% do consumo inicial estimado.'**
  String baselineComparison(String percent);

  /// No description provided for @recordPuff.
  ///
  /// In pt_BR, this message translates to:
  /// **'+ Registrar puff'**
  String get recordPuff;

  /// No description provided for @undoPuff.
  ///
  /// In pt_BR, this message translates to:
  /// **'Desfazer último registro ({date})'**
  String undoPuff(String date);

  /// No description provided for @confirmDay.
  ///
  /// In pt_BR, this message translates to:
  /// **'Confirmar registros de hoje'**
  String get confirmDay;

  /// No description provided for @confirmedDay.
  ///
  /// In pt_BR, this message translates to:
  /// **'Registros de hoje confirmados. Você ainda pode adicionar puffs.'**
  String get confirmedDay;

  /// No description provided for @zeroHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Nenhum puff registrado ainda. Confirme seus registros para distinguir zero consumo de um dia sem informação.'**
  String get zeroHint;

  /// No description provided for @provisionalHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Hoje ainda está em andamento. Dias dentro da meta são contados depois que o dia termina.'**
  String get provisionalHint;

  /// No description provided for @cravingsToday.
  ///
  /// In pt_BR, this message translates to:
  /// **'Vontades atravessadas hoje: {count}'**
  String cravingsToday(int count);

  /// No description provided for @personalProgress.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu progresso pessoal'**
  String get personalProgress;

  /// No description provided for @withinDays.
  ///
  /// In pt_BR, this message translates to:
  /// **'Dias dentro da meta: {count}'**
  String withinDays(int count);

  /// No description provided for @bestStreak.
  ///
  /// In pt_BR, this message translates to:
  /// **'Melhor sequência: {count} dias'**
  String bestStreak(int count);

  /// No description provided for @durationLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'{days} dias, {hours} horas e {minutes} minutos'**
  String durationLabel(int days, int hours, int minutes);

  /// No description provided for @timeWithoutVape.
  ///
  /// In pt_BR, this message translates to:
  /// **'Tempo sem vape'**
  String get timeWithoutVape;

  /// No description provided for @startDateLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'Início: {date}'**
  String startDateLabel(String date);

  /// No description provided for @scheduledStart.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu início está marcado para {date}.'**
  String scheduledStart(String date);

  /// No description provided for @estimatedAvoided.
  ///
  /// In pt_BR, this message translates to:
  /// **'Valor estimado não gasto'**
  String get estimatedAvoided;

  /// No description provided for @moneyExplanation.
  ///
  /// In pt_BR, this message translates to:
  /// **'Estimativa pelo gasto médio informado e pelos períodos sem uso registrados. Não representa economia comprovada.'**
  String get moneyExplanation;

  /// No description provided for @nextQuitMilestone.
  ///
  /// In pt_BR, this message translates to:
  /// **'Próxima conquista: {days} dias'**
  String nextQuitMilestone(int days);

  /// No description provided for @allMilestones.
  ///
  /// In pt_BR, this message translates to:
  /// **'Você alcançou os marcos iniciais. Continue no seu ritmo.'**
  String get allMilestones;

  /// No description provided for @relapseTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Registrar uso de vape?'**
  String get relapseTitle;

  /// No description provided for @relapseBody.
  ///
  /// In pt_BR, this message translates to:
  /// **'Isso não apaga o progresso que você já fez. Vamos registrar 1 puff e começar uma nova sequência agora, mantendo a anterior.'**
  String get relapseBody;

  /// No description provided for @relapseConfirm.
  ///
  /// In pt_BR, this message translates to:
  /// **'Registrar e recomeçar'**
  String get relapseConfirm;

  /// No description provided for @cancelButton.
  ///
  /// In pt_BR, this message translates to:
  /// **'Cancelar'**
  String get cancelButton;

  /// No description provided for @beforeStartUse.
  ///
  /// In pt_BR, this message translates to:
  /// **'O uso será registrado sem alterar sua data de início.'**
  String get beforeStartUse;

  /// No description provided for @lastSevenDays.
  ///
  /// In pt_BR, this message translates to:
  /// **'Últimos 7 dias'**
  String get lastSevenDays;

  /// No description provided for @noRecord.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sem informação'**
  String get noRecord;

  /// No description provided for @dayRecord.
  ///
  /// In pt_BR, this message translates to:
  /// **'{count} puffs · meta {target}'**
  String dayRecord(int count, int target);

  /// No description provided for @dayInProgress.
  ///
  /// In pt_BR, this message translates to:
  /// **'Em andamento'**
  String get dayInProgress;

  /// No description provided for @withinTarget.
  ///
  /// In pt_BR, this message translates to:
  /// **'Dentro da meta'**
  String get withinTarget;

  /// No description provided for @aboveTarget.
  ///
  /// In pt_BR, this message translates to:
  /// **'Acima da meta'**
  String get aboveTarget;

  /// No description provided for @noCompletedDays.
  ///
  /// In pt_BR, this message translates to:
  /// **'A evolução aparecerá após o primeiro dia encerrado com registros.'**
  String get noCompletedDays;

  /// No description provided for @evolutionLess.
  ///
  /// In pt_BR, this message translates to:
  /// **'A média dos dias registrados ficou {percent}% abaixo do consumo inicial estimado.'**
  String evolutionLess(String percent);

  /// No description provided for @evolutionMore.
  ///
  /// In pt_BR, this message translates to:
  /// **'A média dos dias registrados ficou {percent}% acima do consumo inicial estimado.'**
  String evolutionMore(String percent);

  /// No description provided for @historyHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Dias sem informação não contam como dias sem consumo. Uma pausa não apaga suas conquistas.'**
  String get historyHint;

  /// No description provided for @totalQuitTime.
  ///
  /// In pt_BR, this message translates to:
  /// **'Tempo acumulado sem vape'**
  String get totalQuitTime;

  /// No description provided for @longestQuitTime.
  ///
  /// In pt_BR, this message translates to:
  /// **'Maior sequência'**
  String get longestQuitTime;

  /// No description provided for @journeyStart.
  ///
  /// In pt_BR, this message translates to:
  /// **'Início da jornada: {date}'**
  String journeyStart(String date);

  /// No description provided for @sessionHistory.
  ///
  /// In pt_BR, this message translates to:
  /// **'Histórico de sequências'**
  String get sessionHistory;

  /// No description provided for @activeSession.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sequência atual'**
  String get activeSession;

  /// No description provided for @sessionPeriod.
  ///
  /// In pt_BR, this message translates to:
  /// **'{start} até {end}'**
  String sessionPeriod(String start, String end);

  /// No description provided for @achievementsTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Conquistas pessoais'**
  String get achievementsTitle;

  /// No description provided for @noAchievements.
  ///
  /// In pt_BR, this message translates to:
  /// **'Suas conquistas aparecerão aqui, um passo de cada vez.'**
  String get noAchievements;

  /// No description provided for @firstRecordAward.
  ///
  /// In pt_BR, this message translates to:
  /// **'Primeiro registro'**
  String get firstRecordAward;

  /// No description provided for @firstDayAward.
  ///
  /// In pt_BR, this message translates to:
  /// **'Primeiro dia dentro da meta'**
  String get firstDayAward;

  /// No description provided for @threeDaysAward.
  ///
  /// In pt_BR, this message translates to:
  /// **'3 dias de consistência'**
  String get threeDaysAward;

  /// No description provided for @sevenDaysAward.
  ///
  /// In pt_BR, this message translates to:
  /// **'7 dias de consistência'**
  String get sevenDaysAward;

  /// No description provided for @firstCravingAward.
  ///
  /// In pt_BR, this message translates to:
  /// **'Primeira vontade atravessada'**
  String get firstCravingAward;

  /// No description provided for @tenCravingsAward.
  ///
  /// In pt_BR, this message translates to:
  /// **'10 vontades atravessadas'**
  String get tenCravingsAward;

  /// No description provided for @quitDaysAward.
  ///
  /// In pt_BR, this message translates to:
  /// **'{days} dias sem vape'**
  String quitDaysAward(int days);

  /// No description provided for @cravingHeading.
  ///
  /// In pt_BR, this message translates to:
  /// **'Segura só um pouco.'**
  String get cravingHeading;

  /// No description provided for @cravingBody.
  ///
  /// In pt_BR, this message translates to:
  /// **'Vamos fazer uma pausa de 60 segundos. Se for confortável, acompanhe a respiração no seu ritmo.'**
  String get cravingBody;

  /// No description provided for @breatheIn.
  ///
  /// In pt_BR, this message translates to:
  /// **'Inspire suavemente'**
  String get breatheIn;

  /// No description provided for @breatheOut.
  ///
  /// In pt_BR, this message translates to:
  /// **'Solte o ar devagar'**
  String get breatheOut;

  /// No description provided for @breatheOwnPace.
  ///
  /// In pt_BR, this message translates to:
  /// **'Se preferir, apenas observe o tempo passar. Respire de forma confortável.'**
  String get breatheOwnPace;

  /// No description provided for @secondsRemaining.
  ///
  /// In pt_BR, this message translates to:
  /// **'{seconds} segundos'**
  String secondsRemaining(int seconds);

  /// No description provided for @cravingReady.
  ///
  /// In pt_BR, this message translates to:
  /// **'A pausa terminou. Como foi para você?'**
  String get cravingReady;

  /// No description provided for @cravingDone.
  ///
  /// In pt_BR, this message translates to:
  /// **'Consegui passar por essa vontade'**
  String get cravingDone;

  /// No description provided for @cravingFeedback.
  ///
  /// In pt_BR, this message translates to:
  /// **'Você deu espaço a essa pausa. Um passo de cada vez.'**
  String get cravingFeedback;

  /// No description provided for @leavePause.
  ///
  /// In pt_BR, this message translates to:
  /// **'Voltar sem registrar'**
  String get leavePause;

  /// No description provided for @profileLocal.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu perfil fica neste aparelho. Não há conta nem sincronização.'**
  String get profileLocal;

  /// No description provided for @notificationsNotEnabled.
  ///
  /// In pt_BR, this message translates to:
  /// **'Notificações não ativadas. Nenhuma permissão foi solicitada.'**
  String get notificationsNotEnabled;

  /// No description provided for @profileGoal.
  ///
  /// In pt_BR, this message translates to:
  /// **'Objetivo: {goal}'**
  String profileGoal(String goal);

  /// No description provided for @dailyAverageSpend.
  ///
  /// In pt_BR, this message translates to:
  /// **'Gasto médio estimado: {amount}/dia'**
  String dailyAverageSpend(String amount);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
