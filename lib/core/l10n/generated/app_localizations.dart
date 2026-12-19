import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
    Locale('pt', 'BR')
  ];

  /// No description provided for @reasonsPrivate.
  ///
  /// In pt_BR, this message translates to:
  /// **'Só seus. Guardados neste aparelho.'**
  String get reasonsPrivate;

  /// No description provided for @reasonsEmpty.
  ///
  /// In pt_BR, this message translates to:
  /// **'O que faz essa jornada valer a pena para você?'**
  String get reasonsEmpty;

  /// No description provided for @reasonLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'Meu motivo'**
  String get reasonLabel;

  /// No description provided for @removeReason.
  ///
  /// In pt_BR, this message translates to:
  /// **'Remover motivo'**
  String get removeReason;

  /// No description provided for @addReason.
  ///
  /// In pt_BR, this message translates to:
  /// **'Adicionar motivo'**
  String get addReason;

  /// No description provided for @saveReasons.
  ///
  /// In pt_BR, this message translates to:
  /// **'Guardar meus motivos'**
  String get saveReasons;

  /// No description provided for @editReasons.
  ///
  /// In pt_BR, this message translates to:
  /// **'Editar meus motivos'**
  String get editReasons;

  /// No description provided for @rememberYourReasons.
  ///
  /// In pt_BR, this message translates to:
  /// **'Lembre por que você começou'**
  String get rememberYourReasons;

  /// No description provided for @mascotSoundLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'Som do pinguim'**
  String get mascotSoundLabel;

  /// No description provided for @mascotSoundHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Um piu discreto ao tocar.'**
  String get mascotSoundHint;

  /// No description provided for @recentPuffsLess.
  ///
  /// In pt_BR, this message translates to:
  /// **'Nos últimos 3 dias completos, menos puffs que nos 3 anteriores.'**
  String get recentPuffsLess;

  /// No description provided for @recentPuffsMore.
  ///
  /// In pt_BR, this message translates to:
  /// **'Nos últimos 3 dias completos, mais puffs que nos 3 anteriores. Um dia de cada vez.'**
  String get recentPuffsMore;

  /// No description provided for @recentPuffsSteady.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu total de puffs se manteve estável nos últimos dois períodos de 3 dias.'**
  String get recentPuffsSteady;

  /// No description provided for @puffTimingTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Quando você mais vapeia'**
  String get puffTimingTitle;

  /// No description provided for @puffTimingEmpty.
  ///
  /// In pt_BR, this message translates to:
  /// **'Continue registrando para descobrir seus horários de maior uso.'**
  String get puffTimingEmpty;

  /// No description provided for @puffTimingScope.
  ///
  /// In pt_BR, this message translates to:
  /// **'Registros com horário · todo o histórico'**
  String get puffTimingScope;

  /// No description provided for @puffTimingBalanced.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sem predomínio'**
  String get puffTimingBalanced;

  /// No description provided for @puffTimingBalancedBody.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não há um período de maior uso definido.'**
  String get puffTimingBalancedBody;

  /// No description provided for @puffTimingOvernight.
  ///
  /// In pt_BR, this message translates to:
  /// **'Madrugada'**
  String get puffTimingOvernight;

  /// No description provided for @puffTimingMorning.
  ///
  /// In pt_BR, this message translates to:
  /// **'Manhã'**
  String get puffTimingMorning;

  /// No description provided for @puffTimingAfternoon.
  ///
  /// In pt_BR, this message translates to:
  /// **'Tarde'**
  String get puffTimingAfternoon;

  /// No description provided for @puffTimingEvening.
  ///
  /// In pt_BR, this message translates to:
  /// **'Noite'**
  String get puffTimingEvening;

  /// No description provided for @puffTimingOvernightBody.
  ///
  /// In pt_BR, this message translates to:
  /// **'A madrugada é o seu período de maior uso.'**
  String get puffTimingOvernightBody;

  /// No description provided for @puffTimingMorningBody.
  ///
  /// In pt_BR, this message translates to:
  /// **'A manhã é o seu período de maior uso.'**
  String get puffTimingMorningBody;

  /// No description provided for @puffTimingAfternoonBody.
  ///
  /// In pt_BR, this message translates to:
  /// **'A tarde é o seu período de maior uso.'**
  String get puffTimingAfternoonBody;

  /// No description provided for @puffTimingEveningBody.
  ///
  /// In pt_BR, this message translates to:
  /// **'A noite é o seu período de maior uso.'**
  String get puffTimingEveningBody;

  /// No description provided for @authConfigMissing.
  ///
  /// In pt_BR, this message translates to:
  /// **'Este build está sem a configuração da conta. Inicie o app com config/local.json.'**
  String get authConfigMissing;

  /// No description provided for @authStorageUnavailable.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível acessar a sessão segura. No iOS Simulator, reinstale o build assinado com Keychain habilitado e reabra o app. Seus dados não foram apagados.'**
  String get authStorageUnavailable;

  /// No description provided for @authStartupFailed.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível iniciar o serviço de conta. Feche e reabra o app. Se continuar, confira a configuração do build.'**
  String get authStartupFailed;

  /// No description provided for @authCompleteFields.
  ///
  /// In pt_BR, this message translates to:
  /// **'Preencha os campos válidos abaixo para continuar.'**
  String get authCompleteFields;

  /// No description provided for @authEmailTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Confira seu e-mail'**
  String get authEmailTitle;

  /// No description provided for @authSignupSent.
  ///
  /// In pt_BR, this message translates to:
  /// **'Enviamos as instruções de confirmação para:'**
  String get authSignupSent;

  /// No description provided for @authSignupInstructions.
  ///
  /// In pt_BR, this message translates to:
  /// **'Abra o link no mesmo aparelho em que iniciou o cadastro. Confira também o spam. Se este e-mail já tiver conta, tente entrar ou recuperar a senha.'**
  String get authSignupInstructions;

  /// No description provided for @authRecoverySent.
  ///
  /// In pt_BR, this message translates to:
  /// **'Se houver uma conta com este e-mail, enviaremos um link para redefinir a senha. Confira também o spam.'**
  String get authRecoverySent;

  /// No description provided for @authBackToForm.
  ///
  /// In pt_BR, this message translates to:
  /// **'Usar outro e-mail'**
  String get authBackToForm;

  /// No description provided for @authNetworkError.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível conectar. Confira sua internet e tente novamente.'**
  String get authNetworkError;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In pt_BR, this message translates to:
  /// **'E-mail ou senha incorretos. Confira e tente novamente.'**
  String get authInvalidCredentials;

  /// No description provided for @authUnconfirmed.
  ///
  /// In pt_BR, this message translates to:
  /// **'Confirme seu e-mail antes de entrar. Procure a mensagem de confirmação na caixa de entrada ou no spam.'**
  String get authUnconfirmed;

  /// No description provided for @authRateLimit.
  ///
  /// In pt_BR, this message translates to:
  /// **'Muitas tentativas em pouco tempo. Aguarde alguns minutos antes de tentar novamente.'**
  String get authRateLimit;

  /// No description provided for @authPasswordRejected.
  ///
  /// In pt_BR, this message translates to:
  /// **'A senha não atende aos requisitos ou é igual à anterior. Escolha outra senha mais forte.'**
  String get authPasswordRejected;

  /// No description provided for @authSignupUnavailable.
  ///
  /// In pt_BR, this message translates to:
  /// **'O cadastro por e-mail está indisponível no momento. Tente novamente mais tarde.'**
  String get authSignupUnavailable;

  /// No description provided for @authEmailRejected.
  ///
  /// In pt_BR, this message translates to:
  /// **'Este e-mail não pode receber o cadastro. Confira o endereço ou tente outro e-mail.'**
  String get authEmailRejected;

  /// No description provided for @authExistingAccount.
  ///
  /// In pt_BR, this message translates to:
  /// **'Já existe uma conta com este e-mail. Entre ou recupere sua senha.'**
  String get authExistingAccount;

  /// No description provided for @authExpiredLink.
  ///
  /// In pt_BR, this message translates to:
  /// **'Este link expirou ou não pôde ser validado. Solicite outro e abra no mesmo aparelho.'**
  String get authExpiredLink;

  /// No description provided for @authPasswordRequired.
  ///
  /// In pt_BR, this message translates to:
  /// **'Informe sua senha.'**
  String get authPasswordRequired;

  /// No description provided for @progressRecentSummary.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sua evolução, dia após dia.'**
  String get progressRecentSummary;

  /// No description provided for @chartNoDataHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Os dias sem registro ficam vazios.'**
  String get chartNoDataHint;

  /// No description provided for @appName.
  ///
  /// In pt_BR, this message translates to:
  /// **'DesVape'**
  String get appName;

  /// No description provided for @signIn.
  ///
  /// In pt_BR, this message translates to:
  /// **'Entrar'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In pt_BR, this message translates to:
  /// **'Criar conta'**
  String get signUp;

  /// No description provided for @recoverAccount.
  ///
  /// In pt_BR, this message translates to:
  /// **'Recuperar senha'**
  String get recoverAccount;

  /// No description provided for @newPassword.
  ///
  /// In pt_BR, this message translates to:
  /// **'Nova senha'**
  String get newPassword;

  /// No description provided for @emailLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'E-mail'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'Senha'**
  String get passwordLabel;

  /// No description provided for @confirmPassword.
  ///
  /// In pt_BR, this message translates to:
  /// **'Confirmar senha'**
  String get confirmPassword;

  /// No description provided for @authHeadline.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu próximo passo\ncomeça aqui.'**
  String get authHeadline;

  /// No description provided for @authSubtitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Uma conta sua. Uma jornada no seu ritmo.'**
  String get authSubtitle;

  /// No description provided for @emailInvalid.
  ///
  /// In pt_BR, this message translates to:
  /// **'Informe um e-mail válido.'**
  String get emailInvalid;

  /// No description provided for @passwordInvalid.
  ///
  /// In pt_BR, this message translates to:
  /// **'Use de 8 a 128 caracteres.'**
  String get passwordInvalid;

  /// No description provided for @passwordMismatch.
  ///
  /// In pt_BR, this message translates to:
  /// **'As senhas precisam ser iguais.'**
  String get passwordMismatch;

  /// No description provided for @authError.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível concluir. Confira os dados e sua conexão.'**
  String get authError;

  /// No description provided for @credentialsError.
  ///
  /// In pt_BR, this message translates to:
  /// **'Confira e-mail e senha. Se necessário, confirme seu e-mail.'**
  String get credentialsError;

  /// No description provided for @authEmailSent.
  ///
  /// In pt_BR, this message translates to:
  /// **'Confira seu e-mail para continuar. Se houver uma conta elegível, você receberá as instruções.'**
  String get authEmailSent;

  /// No description provided for @sendRecovery.
  ///
  /// In pt_BR, this message translates to:
  /// **'Enviar instruções'**
  String get sendRecovery;

  /// No description provided for @savePassword.
  ///
  /// In pt_BR, this message translates to:
  /// **'Salvar nova senha'**
  String get savePassword;

  /// No description provided for @forgotPassword.
  ///
  /// In pt_BR, this message translates to:
  /// **'Esqueci minha senha'**
  String get forgotPassword;

  /// No description provided for @authSetup.
  ///
  /// In pt_BR, this message translates to:
  /// **'A conexão com a conta está indisponível. Confira a configuração do app e reinicie.'**
  String get authSetup;

  /// No description provided for @guestAccess.
  ///
  /// In pt_BR, this message translates to:
  /// **'Continuar sem conta · desenvolvimento'**
  String get guestAccess;

  /// No description provided for @signOut.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sair da conta'**
  String get signOut;

  /// No description provided for @guestAccount.
  ///
  /// In pt_BR, this message translates to:
  /// **'Modo local de desenvolvimento'**
  String get guestAccount;

  /// No description provided for @accountEmailHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'A sincronização da jornada é opcional e pode ser ativada nas Configurações.'**
  String get accountEmailHint;

  /// No description provided for @profilePending.
  ///
  /// In pt_BR, this message translates to:
  /// **'Alterações locais aguardando sincronização.'**
  String get profilePending;

  /// No description provided for @syncProfile.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sincronizar perfil'**
  String get syncProfile;

  /// No description provided for @profileSyncError.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível sincronizar agora. Seus dados locais foram mantidos.'**
  String get profileSyncError;

  /// No description provided for @changePhoto.
  ///
  /// In pt_BR, this message translates to:
  /// **'Alterar foto'**
  String get changePhoto;

  /// No description provided for @photoConfirm.
  ///
  /// In pt_BR, this message translates to:
  /// **'Usar esta foto'**
  String get photoConfirm;

  /// No description provided for @photoPreview.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sua foto'**
  String get photoPreview;

  /// No description provided for @photoError.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível usar a foto. Confira a permissão da galeria e sua conexão.'**
  String get photoError;

  /// No description provided for @photoHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'A foto será salva em sua conta. O enquadramento circular usa o centro da imagem.'**
  String get photoHint;

  /// No description provided for @accountSection.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sua conta'**
  String get accountSection;

  /// No description provided for @freePlanLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'Plano Free'**
  String get freePlanLabel;

  /// No description provided for @photoSignIn.
  ///
  /// In pt_BR, this message translates to:
  /// **'Entre em uma conta para adicionar sua foto.'**
  String get photoSignIn;

  /// No description provided for @blockTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Um espaço para cada peça.'**
  String get blockTitle;

  /// No description provided for @blockHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Encaixe todas as peças nos espaços.'**
  String get blockHint;

  /// No description provided for @blockRound.
  ///
  /// In pt_BR, this message translates to:
  /// **'Rodada'**
  String get blockRound;

  /// No description provided for @blockPlaced.
  ///
  /// In pt_BR, this message translates to:
  /// **'Peça encaixada'**
  String get blockPlaced;

  /// No description provided for @blockRetry.
  ///
  /// In pt_BR, this message translates to:
  /// **'Jogar outro puzzle'**
  String get blockRetry;

  /// No description provided for @blockNoFit.
  ///
  /// In pt_BR, this message translates to:
  /// **'Essa peça não cabe aqui. Tente outro espaço.'**
  String get blockNoFit;

  /// No description provided for @blockEnd.
  ///
  /// In pt_BR, this message translates to:
  /// **'A vontade passou?'**
  String get blockEnd;

  /// No description provided for @blockOption.
  ///
  /// In pt_BR, this message translates to:
  /// **'Puzzle de encaixe'**
  String get blockOption;

  /// No description provided for @blockOptionHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Uma forma de cada vez · 30–60 segundos'**
  String get blockOptionHint;

  /// No description provided for @blockNext.
  ///
  /// In pt_BR, this message translates to:
  /// **'Próxima rodada'**
  String get blockNext;

  /// No description provided for @blockDone.
  ///
  /// In pt_BR, this message translates to:
  /// **'Tudo se encaixou.'**
  String get blockDone;

  /// No description provided for @plusPill.
  ///
  /// In pt_BR, this message translates to:
  /// **'Plus ✦'**
  String get plusPill;

  /// No description provided for @premiumUnavailable.
  ///
  /// In pt_BR, this message translates to:
  /// **'O Plus ainda não está disponível para compra. Explore a prévia sem cobrança.'**
  String get premiumUnavailable;

  /// No description provided for @mascotAlt.
  ///
  /// In pt_BR, this message translates to:
  /// **'Companheiro DesVape'**
  String get mascotAlt;

  /// No description provided for @logoutHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Os registros ficam neste aparelho e reaparecem ao entrar nesta mesma conta.'**
  String get logoutHint;

  /// No description provided for @profileNameOnly.
  ///
  /// In pt_BR, this message translates to:
  /// **'Nome'**
  String get profileNameOnly;

  /// No description provided for @profileSynced.
  ///
  /// In pt_BR, this message translates to:
  /// **'Perfil sincronizado'**
  String get profileSynced;

  /// No description provided for @plusHome.
  ///
  /// In pt_BR, this message translates to:
  /// **'Conhecer DesVape Plus'**
  String get plusHome;

  /// No description provided for @plusHomeHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Uma prévia do próximo passo'**
  String get plusHomeHint;

  /// No description provided for @personalSection.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu perfil'**
  String get personalSection;

  /// No description provided for @editPersonal.
  ///
  /// In pt_BR, this message translates to:
  /// **'Editar perfil'**
  String get editPersonal;

  /// No description provided for @nameLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'Como podemos chamar você?'**
  String get nameLabel;

  /// No description provided for @nameHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu nome ou apelido'**
  String get nameHint;

  /// No description provided for @personalHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Só neste aparelho. Você pode deixar o nome em branco.'**
  String get personalHint;

  /// No description provided for @avatarLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'Escolha seu símbolo'**
  String get avatarLabel;

  /// No description provided for @avatarWind.
  ///
  /// In pt_BR, this message translates to:
  /// **'Vento'**
  String get avatarWind;

  /// No description provided for @avatarHorizon.
  ///
  /// In pt_BR, this message translates to:
  /// **'Horizonte'**
  String get avatarHorizon;

  /// No description provided for @avatarSpark.
  ///
  /// In pt_BR, this message translates to:
  /// **'Centelha'**
  String get avatarSpark;

  /// No description provided for @avatarTide.
  ///
  /// In pt_BR, this message translates to:
  /// **'Maré'**
  String get avatarTide;

  /// No description provided for @savePersonal.
  ///
  /// In pt_BR, this message translates to:
  /// **'Salvar perfil'**
  String get savePersonal;

  /// No description provided for @invalidName.
  ///
  /// In pt_BR, this message translates to:
  /// **'Use até 40 caracteres, sem quebras de linha.'**
  String get invalidName;

  /// No description provided for @appearanceSystem.
  ///
  /// In pt_BR, this message translates to:
  /// **'Automático'**
  String get appearanceSystem;

  /// No description provided for @appearanceLight.
  ///
  /// In pt_BR, this message translates to:
  /// **'Claro'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In pt_BR, this message translates to:
  /// **'Escuro'**
  String get appearanceDark;

  /// No description provided for @saveAppearance.
  ///
  /// In pt_BR, this message translates to:
  /// **'Usar esta aparência'**
  String get saveAppearance;

  /// No description provided for @personalFallback.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu espaço'**
  String get personalFallback;

  /// No description provided for @personalSaved.
  ///
  /// In pt_BR, this message translates to:
  /// **'Perfil atualizado'**
  String get personalSaved;

  /// No description provided for @fittingOption.
  ///
  /// In pt_BR, this message translates to:
  /// **'Encaixar as peças'**
  String get fittingOption;

  /// No description provided for @fittingHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Um pequeno mosaico · até 2 minutos'**
  String get fittingHint;

  /// No description provided for @fittingTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Cada peça, no seu lugar.'**
  String get fittingTitle;

  /// No description provided for @fittingInstruction.
  ///
  /// In pt_BR, this message translates to:
  /// **'Escolha uma peça e toque no espaço com a mesma forma. Ou arraste para encaixar.'**
  String get fittingInstruction;

  /// No description provided for @fittingFinished.
  ///
  /// In pt_BR, this message translates to:
  /// **'Tudo se encaixou. Como você está?'**
  String get fittingFinished;

  /// No description provided for @fittingTimeUp.
  ///
  /// In pt_BR, this message translates to:
  /// **'Pode deixar assim. Como você está?'**
  String get fittingTimeUp;

  /// No description provided for @fittingPiece.
  ///
  /// In pt_BR, this message translates to:
  /// **'Peça'**
  String get fittingPiece;

  /// No description provided for @fittingSlot.
  ///
  /// In pt_BR, this message translates to:
  /// **'Espaço'**
  String get fittingSlot;

  /// No description provided for @fittingPlaced.
  ///
  /// In pt_BR, this message translates to:
  /// **'Encaixado'**
  String get fittingPlaced;

  /// No description provided for @fittingSelected.
  ///
  /// In pt_BR, this message translates to:
  /// **'Selecionada'**
  String get fittingSelected;

  /// No description provided for @fittingNext.
  ///
  /// In pt_BR, this message translates to:
  /// **'Próximo mosaico'**
  String get fittingNext;

  /// No description provided for @fittingStage.
  ///
  /// In pt_BR, this message translates to:
  /// **'Mosaico'**
  String get fittingStage;

  /// No description provided for @plusBenefitTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Mais apoio para o seu caminho.'**
  String get plusBenefitTitle;

  /// No description provided for @plusBenefitBody.
  ///
  /// In pt_BR, this message translates to:
  /// **'Novas formas de pausar, entender seu ritmo e seguir com intenção.'**
  String get plusBenefitBody;

  /// No description provided for @plusPreviewNote.
  ///
  /// In pt_BR, this message translates to:
  /// **'Em planejamento · nada será cobrado'**
  String get plusPreviewNote;

  /// No description provided for @plusFreeNote.
  ///
  /// In pt_BR, this message translates to:
  /// **'Nome, avatar, temas e ferramentas atuais continuam gratuitos.'**
  String get plusFreeNote;

  /// No description provided for @plansTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Planos'**
  String get plansTitle;

  /// No description provided for @plansPreview.
  ///
  /// In pt_BR, this message translates to:
  /// **'Prévia · sem cobrança'**
  String get plansPreview;

  /// No description provided for @plansHeading.
  ///
  /// In pt_BR, this message translates to:
  /// **'Mais possibilidades.\nNo seu tempo.'**
  String get plansHeading;

  /// No description provided for @plansNotice.
  ///
  /// In pt_BR, this message translates to:
  /// **'Todos os recursos atuais continuam disponíveis. O Premium ainda está em planejamento.'**
  String get plansNotice;

  /// No description provided for @freePlan.
  ///
  /// In pt_BR, this message translates to:
  /// **'Gratuito'**
  String get freePlan;

  /// No description provided for @availableNow.
  ///
  /// In pt_BR, this message translates to:
  /// **'Disponível hoje'**
  String get availableNow;

  /// No description provided for @premiumPlan.
  ///
  /// In pt_BR, this message translates to:
  /// **'DesVape Plus'**
  String get premiumPlan;

  /// No description provided for @plannedLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'Planejado'**
  String get plannedLabel;

  /// No description provided for @premiumNotice.
  ///
  /// In pt_BR, this message translates to:
  /// **'Recursos propostos, ainda não disponíveis. Preços e condições serão definidos antes do lançamento.'**
  String get premiumNotice;

  /// No description provided for @freeTracking.
  ///
  /// In pt_BR, this message translates to:
  /// **'Registro de puffs e desfazer'**
  String get freeTracking;

  /// No description provided for @freeTimer.
  ///
  /// In pt_BR, this message translates to:
  /// **'Tempo sem vape e retomadas'**
  String get freeTimer;

  /// No description provided for @freeProgress.
  ///
  /// In pt_BR, this message translates to:
  /// **'Gráficos, histórico e conquistas atuais'**
  String get freeProgress;

  /// No description provided for @freeCraving.
  ///
  /// In pt_BR, this message translates to:
  /// **'Respiração, memória e encaixe'**
  String get freeCraving;

  /// No description provided for @premiumHistory.
  ///
  /// In pt_BR, this message translates to:
  /// **'Análises e filtros de histórico'**
  String get premiumHistory;

  /// No description provided for @premiumAchievements.
  ///
  /// In pt_BR, this message translates to:
  /// **'Conquistas avançadas'**
  String get premiumAchievements;

  /// No description provided for @premiumPersonalization.
  ///
  /// In pt_BR, this message translates to:
  /// **'Temas exclusivos e novas distrações'**
  String get premiumPersonalization;

  /// No description provided for @premiumGuidance.
  ///
  /// In pt_BR, this message translates to:
  /// **'Plano guiado'**
  String get premiumGuidance;

  /// No description provided for @keepFree.
  ///
  /// In pt_BR, this message translates to:
  /// **'Continuar com o gratuito'**
  String get keepFree;

  /// No description provided for @viewPlans.
  ///
  /// In pt_BR, this message translates to:
  /// **'Conhecer os planos'**
  String get viewPlans;

  /// No description provided for @appearanceLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'Aparência'**
  String get appearanceLabel;

  /// No description provided for @systemAppearance.
  ///
  /// In pt_BR, this message translates to:
  /// **'Automática · acompanha o sistema'**
  String get systemAppearance;

  /// No description provided for @chartDetails.
  ///
  /// In pt_BR, this message translates to:
  /// **'Como ler os gráficos'**
  String get chartDetails;

  /// No description provided for @chartReduceShort.
  ///
  /// In pt_BR, this message translates to:
  /// **'Puffs por dia · traço = meta'**
  String get chartReduceShort;

  /// No description provided for @chartQuitShort.
  ///
  /// In pt_BR, this message translates to:
  /// **'Puffs por dia · hoje parcial'**
  String get chartQuitShort;

  /// No description provided for @mapShort.
  ///
  /// In pt_BR, this message translates to:
  /// **'28 dias · toque para ver'**
  String get mapShort;

  /// No description provided for @chartEmptyKey.
  ///
  /// In pt_BR, this message translates to:
  /// **'Vazio: sem informação · verde forte: zero'**
  String get chartEmptyKey;

  /// No description provided for @chartTimeEmptyKey.
  ///
  /// In pt_BR, this message translates to:
  /// **'Vazio: sem intervalo registrado'**
  String get chartTimeEmptyKey;

  /// No description provided for @previousSession.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sequência anterior'**
  String get previousSession;

  /// No description provided for @olderSession.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sequência encerrada'**
  String get olderSession;

  /// No description provided for @showAchievements.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ver conquistas'**
  String get showAchievements;

  /// No description provided for @focusTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu passo agora'**
  String get focusTitle;

  /// No description provided for @focusScheduled.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu começo está marcado. Conheça uma pausa que combine com você.'**
  String get focusScheduled;

  /// No description provided for @focusFirstHour.
  ///
  /// In pt_BR, this message translates to:
  /// **'Uma hora de cada vez. Você pode começar por uma pausa.'**
  String get focusFirstHour;

  /// No description provided for @focusPause.
  ///
  /// In pt_BR, this message translates to:
  /// **'Se a vontade vier, escolha uma pausa.'**
  String get focusPause;

  /// No description provided for @focusObserve.
  ///
  /// In pt_BR, this message translates to:
  /// **'Observe seu ritmo. Registre sem se julgar.'**
  String get focusObserve;

  /// No description provided for @focusContinue.
  ///
  /// In pt_BR, this message translates to:
  /// **'Hoje foi difícil. O próximo passo ainda é seu.'**
  String get focusContinue;

  /// No description provided for @openSupport.
  ///
  /// In pt_BR, this message translates to:
  /// **'Encontrar uma pausa'**
  String get openSupport;

  /// No description provided for @journeyNarrativeTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu caminho está aqui.'**
  String get journeyNarrativeTitle;

  /// No description provided for @journeyNarrativeEmpty.
  ///
  /// In pt_BR, this message translates to:
  /// **'O primeiro passo já aconteceu: você escolheu começar.'**
  String get journeyNarrativeEmpty;

  /// No description provided for @journeyNarrative.
  ///
  /// In pt_BR, this message translates to:
  /// **'{count, plural, =1{Você atravessou uma vontade. Esse passo faz parte da sua história.} other{Você atravessou {count} vontades. Cada pausa faz parte da sua história.}}'**
  String journeyNarrative(int count);

  /// No description provided for @journeyHistoryNote.
  ///
  /// In pt_BR, this message translates to:
  /// **'Recomeçar não apaga o que veio antes.'**
  String get journeyHistoryNote;

  /// No description provided for @showOlderSessions.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ver sequências anteriores'**
  String get showOlderSessions;

  /// No description provided for @showFewerSessions.
  ///
  /// In pt_BR, this message translates to:
  /// **'Mostrar menos'**
  String get showFewerSessions;

  /// No description provided for @recentChartCaption.
  ///
  /// In pt_BR, this message translates to:
  /// **'Uma semana do seu caminho'**
  String get recentChartCaption;

  /// No description provided for @supportHeading.
  ///
  /// In pt_BR, this message translates to:
  /// **'Vamos passar por isso juntos.'**
  String get supportHeading;

  /// No description provided for @supportSubtitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Escolha algo para ocupar os próximos minutos.'**
  String get supportSubtitle;

  /// No description provided for @breathingOption.
  ///
  /// In pt_BR, this message translates to:
  /// **'Respirar por 60 segundos'**
  String get breathingOption;

  /// No description provided for @breathingHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Um ritmo tranquilo, sem pressa.'**
  String get breathingHint;

  /// No description provided for @puzzleOption.
  ///
  /// In pt_BR, this message translates to:
  /// **'Distrair a mente'**
  String get puzzleOption;

  /// No description provided for @puzzleHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Encontre os pares · até 2 minutos.'**
  String get puzzleHint;

  /// No description provided for @waitOption.
  ///
  /// In pt_BR, this message translates to:
  /// **'Esperar 5 minutos'**
  String get waitOption;

  /// No description provided for @waitHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Você não precisa resolver tudo agora.'**
  String get waitHint;

  /// No description provided for @memoryTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Um par de cada vez.'**
  String get memoryTitle;

  /// No description provided for @memoryInstruction.
  ///
  /// In pt_BR, this message translates to:
  /// **'Toque em duas peças e encontre os 8 pares.'**
  String get memoryInstruction;

  /// No description provided for @memoryFinished.
  ///
  /// In pt_BR, this message translates to:
  /// **'Pares encontrados. Como você está?'**
  String get memoryFinished;

  /// No description provided for @memoryTimeUp.
  ///
  /// In pt_BR, this message translates to:
  /// **'Por hoje, está bom. Como você está?'**
  String get memoryTimeUp;

  /// No description provided for @urgePassed.
  ///
  /// In pt_BR, this message translates to:
  /// **'A vontade passou?'**
  String get urgePassed;

  /// No description provided for @chooseAnother.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ainda não. Escolher outra atividade'**
  String get chooseAnother;

  /// No description provided for @backToSupport.
  ///
  /// In pt_BR, this message translates to:
  /// **'Voltar às opções'**
  String get backToSupport;

  /// No description provided for @memoryHidden.
  ///
  /// In pt_BR, this message translates to:
  /// **'Peça {position}, virada'**
  String memoryHidden(int position);

  /// No description provided for @memoryVisible.
  ///
  /// In pt_BR, this message translates to:
  /// **'Peça {position}, símbolo {symbol}'**
  String memoryVisible(int position, int symbol);

  /// No description provided for @memoryMatched.
  ///
  /// In pt_BR, this message translates to:
  /// **'Par encontrado, símbolo {symbol}'**
  String memoryMatched(int symbol);

  /// No description provided for @shortDays.
  ///
  /// In pt_BR, this message translates to:
  /// **'{count, plural, =0{0 dias} =1{1 dia} other{{count} dias}}'**
  String shortDays(int count);

  /// No description provided for @milestoneRemaining.
  ///
  /// In pt_BR, this message translates to:
  /// **'Faltam {time} nesta sequência'**
  String milestoneRemaining(String time);

  /// No description provided for @totalCravingsLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'Vontades superadas'**
  String get totalCravingsLabel;

  /// No description provided for @shortBestLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'Melhor sequência'**
  String get shortBestLabel;

  /// No description provided for @shortTotalLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'Tempo acumulado'**
  String get shortTotalLabel;

  /// No description provided for @lessIntensity.
  ///
  /// In pt_BR, this message translates to:
  /// **'0 puffs'**
  String get lessIntensity;

  /// No description provided for @moreIntensity.
  ///
  /// In pt_BR, this message translates to:
  /// **'Mais puffs'**
  String get moreIntensity;

  /// No description provided for @historyMap.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu ritmo, dia a dia'**
  String get historyMap;

  /// No description provided for @historyMapHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Últimos 28 dias · toque em um dia para ver o detalhe.'**
  String get historyMapHint;

  /// No description provided for @puffChartHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Puffs registrados · a marca indica a meta de cada dia. Hoje é parcial.'**
  String get puffChartHint;

  /// No description provided for @quitChartHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Puffs registrados por dia. Zero registrado é positivo; ausência de registro não confirma zero. Hoje é parcial.'**
  String get quitChartHint;

  /// No description provided for @heatmapPuffLegend.
  ///
  /// In pt_BR, this message translates to:
  /// **'Menos puffs = verde mais forte. Zero registrado recebe o maior destaque.'**
  String get heatmapPuffLegend;

  /// No description provided for @heatmapQuitLegend.
  ///
  /// In pt_BR, this message translates to:
  /// **'Menos puffs = verde mais forte. Zero registrado recebe o maior destaque.'**
  String get heatmapQuitLegend;

  /// No description provided for @hoursRecorded.
  ///
  /// In pt_BR, this message translates to:
  /// **'{hours} h de registro'**
  String hoursRecorded(String hours);

  /// No description provided for @yourNumbers.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu ponto de partida'**
  String get yourNumbers;

  /// No description provided for @preferencesSection.
  ///
  /// In pt_BR, this message translates to:
  /// **'Preferências'**
  String get preferencesSection;

  /// No description provided for @aboutSection.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sobre o DesVape'**
  String get aboutSection;

  /// No description provided for @localProfileLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sua jornada'**
  String get localProfileLabel;

  /// No description provided for @currentGoalLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu objetivo'**
  String get currentGoalLabel;

  /// No description provided for @recentEvolution.
  ///
  /// In pt_BR, this message translates to:
  /// **'Evolução recente'**
  String get recentEvolution;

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

  /// No description provided for @communityTab.
  ///
  /// In pt_BR, this message translates to:
  /// **'Comunidade'**
  String get communityTab;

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
  /// **'Consumo inicial: {value, plural, =1{1 puff/dia} other{{value} puffs/dia}}'**
  String summaryPuffs(int value);

  /// No description provided for @summaryTarget.
  ///
  /// In pt_BR, this message translates to:
  /// **'Meta inicial: {value, plural, =0{0 puffs/dia} =1{1 puff/dia} other{{value} puffs/dia}}'**
  String summaryTarget(int value);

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
  /// **'Etapa {step} de 4'**
  String onboardingStep(int step);

  /// No description provided for @todayHeading.
  ///
  /// In pt_BR, this message translates to:
  /// **'Hoje, no seu ritmo'**
  String get todayHeading;

  /// No description provided for @puffCounter.
  ///
  /// In pt_BR, this message translates to:
  /// **'{count} / {target, plural, =1{1 puff} other{{target} puffs}}'**
  String puffCounter(int count, int target);

  /// No description provided for @remainingPuffs.
  ///
  /// In pt_BR, this message translates to:
  /// **'{count, plural, =0{0 puffs restantes para sua meta de hoje.} =1{1 puff restante para sua meta de hoje.} other{{count} puffs restantes para sua meta de hoje.}}'**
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
  /// **'Hoje é parcial. A meta é contabilizada ao fim do dia.'**
  String get provisionalHint;

  /// No description provided for @cravingsToday.
  ///
  /// In pt_BR, this message translates to:
  /// **'{count, plural, =0{0 vontades atravessadas hoje} =1{1 vontade atravessada hoje} other{{count} vontades atravessadas hoje}}'**
  String cravingsToday(int count);

  /// No description provided for @personalProgress.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu progresso pessoal'**
  String get personalProgress;

  /// No description provided for @withinDays.
  ///
  /// In pt_BR, this message translates to:
  /// **'{count, plural, =0{0 dias dentro da meta} =1{1 dia dentro da meta} other{{count} dias dentro da meta}}'**
  String withinDays(int count);

  /// No description provided for @bestStreak.
  ///
  /// In pt_BR, this message translates to:
  /// **'Melhor sequência: {count, plural, =0{0 dias} =1{1 dia} other{{count} dias}}'**
  String bestStreak(int count);

  /// No description provided for @durationLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'{days, plural, =0{0 dias} =1{1 dia} other{{days} dias}}, {hours, plural, =0{0 horas} =1{1 hora} other{{hours} horas}} e {minutes, plural, =0{0 minutos} =1{1 minuto} other{{minutes} minutos}}'**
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
  /// **'Próxima conquista: {days, plural, =1{1 dia} other{{days} dias}}'**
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
  /// **'{count, plural, =0{0 puffs} =1{1 puff} other{{count} puffs}} · meta {target}'**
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
  /// **'Média registrada: {percent}% abaixo da estimativa inicial.'**
  String evolutionLess(String percent);

  /// No description provided for @evolutionMore.
  ///
  /// In pt_BR, this message translates to:
  /// **'Média registrada: {percent}% acima da estimativa inicial.'**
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
  /// **'{days, plural, =1{1 dia sem vape} other{{days} dias sem vape}}'**
  String quitDaysAward(int days);

  /// No description provided for @cravingHeading.
  ///
  /// In pt_BR, this message translates to:
  /// **'Segura só um pouco.'**
  String get cravingHeading;

  /// No description provided for @cravingBody.
  ///
  /// In pt_BR, this message translates to:
  /// **'Segura só mais um pouco. Siga seu ritmo.'**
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
  /// **'Respire como for confortável. Ou só acompanhe o tempo.'**
  String get breatheOwnPace;

  /// No description provided for @secondsRemaining.
  ///
  /// In pt_BR, this message translates to:
  /// **'{seconds, plural, =0{0 segundos} =1{1 segundo} other{{seconds} segundos}}'**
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
  /// **'Escolha nas Configurações se quer sincronizar sua jornada entre aparelhos.'**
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

  /// No description provided for @optionalSpend.
  ///
  /// In pt_BR, this message translates to:
  /// **'Gasto e frequência · opcional'**
  String get optionalSpend;

  /// No description provided for @paywallTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Continue sua jornada'**
  String get paywallTitle;

  /// No description provided for @paywallSubtitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Tenha o DesVape ao seu lado enquanto você reduz ou deixa o vape.'**
  String get paywallSubtitle;

  /// No description provided for @paywallProgress.
  ///
  /// In pt_BR, this message translates to:
  /// **'Acompanhe seu progresso'**
  String get paywallProgress;

  /// No description provided for @paywallCraving.
  ///
  /// In pt_BR, this message translates to:
  /// **'Supere momentos de vontade'**
  String get paywallCraving;

  /// No description provided for @paywallGoals.
  ///
  /// In pt_BR, this message translates to:
  /// **'Metas e conquistas'**
  String get paywallGoals;

  /// No description provided for @paywallHistory.
  ///
  /// In pt_BR, this message translates to:
  /// **'Veja sua evolução ao longo do tempo'**
  String get paywallHistory;

  /// No description provided for @trialPreview.
  ///
  /// In pt_BR, this message translates to:
  /// **'{days, plural, =1{1 dia grátis} other{{days} dias grátis}}'**
  String trialPreview(int days);

  /// No description provided for @monthlyPlan.
  ///
  /// In pt_BR, this message translates to:
  /// **'Mensal'**
  String get monthlyPlan;

  /// No description provided for @fullExperience.
  ///
  /// In pt_BR, this message translates to:
  /// **'A experiência completa'**
  String get fullExperience;

  /// No description provided for @pricePending.
  ///
  /// In pt_BR, this message translates to:
  /// **'Preço ainda não definido'**
  String get pricePending;

  /// No description provided for @billingPreviewNotice.
  ///
  /// In pt_BR, this message translates to:
  /// **'Prévia de assinatura. Nenhuma compra ou trial será iniciado nesta versão.'**
  String get billingPreviewNotice;

  /// No description provided for @billingTermsPreview.
  ///
  /// In pt_BR, this message translates to:
  /// **'Após o período grátis, a assinatura será renovada automaticamente. Cancele quando quiser.'**
  String get billingTermsPreview;

  /// No description provided for @trialUnavailable.
  ///
  /// In pt_BR, this message translates to:
  /// **'Trial disponível em breve'**
  String get trialUnavailable;

  /// No description provided for @restorePurchases.
  ///
  /// In pt_BR, this message translates to:
  /// **'Restaurar compras'**
  String get restorePurchases;

  /// No description provided for @restoreUnavailable.
  ///
  /// In pt_BR, this message translates to:
  /// **'A restauração estará disponível quando as compras forem integradas.'**
  String get restoreUnavailable;

  /// No description provided for @restoreNoAccess.
  ///
  /// In pt_BR, this message translates to:
  /// **'Nenhuma assinatura ativa foi encontrada.'**
  String get restoreNoAccess;

  /// No description provided for @developmentContinue.
  ///
  /// In pt_BR, this message translates to:
  /// **'Testar o app · modo desenvolvimento'**
  String get developmentContinue;

  /// No description provided for @developmentAccessHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Acesso temporário para testar. Não é trial nem assinatura.'**
  String get developmentAccessHint;

  /// No description provided for @backToApp.
  ///
  /// In pt_BR, this message translates to:
  /// **'Voltar ao app'**
  String get backToApp;

  /// No description provided for @accountPreferences.
  ///
  /// In pt_BR, this message translates to:
  /// **'Conta e preferências'**
  String get accountPreferences;

  /// No description provided for @subscriptionInactive.
  ///
  /// In pt_BR, this message translates to:
  /// **'Assinatura não ativada'**
  String get subscriptionInactive;

  /// No description provided for @subscriptionTrial.
  ///
  /// In pt_BR, this message translates to:
  /// **'Trial ativo'**
  String get subscriptionTrial;

  /// No description provided for @subscriptionActive.
  ///
  /// In pt_BR, this message translates to:
  /// **'Assinatura ativa'**
  String get subscriptionActive;

  /// No description provided for @subscriptionExpired.
  ///
  /// In pt_BR, this message translates to:
  /// **'Assinatura expirada'**
  String get subscriptionExpired;

  /// No description provided for @subscriptionPreview.
  ///
  /// In pt_BR, this message translates to:
  /// **'Acesso de desenvolvimento'**
  String get subscriptionPreview;

  /// No description provided for @subscriptionLoadFailed.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível verificar seu acesso. Tente novamente.'**
  String get subscriptionLoadFailed;

  /// No description provided for @subscriptionRetry.
  ///
  /// In pt_BR, this message translates to:
  /// **'Verificar acesso'**
  String get subscriptionRetry;

  /// No description provided for @paywallStartingPoint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu ponto de partida'**
  String get paywallStartingPoint;

  /// No description provided for @blockTapHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Toque na peça e depois no espaço. Toque na peça encaixada para retirá-la.'**
  String get blockTapHint;

  /// No description provided for @blockOccupied.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ocupado'**
  String get blockOccupied;

  /// No description provided for @blockEmpty.
  ///
  /// In pt_BR, this message translates to:
  /// **'Livre'**
  String get blockEmpty;

  /// No description provided for @urgeYes.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sim, passou'**
  String get urgeYes;

  /// No description provided for @urgeNotYet.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ainda não'**
  String get urgeNotYet;

  /// No description provided for @myReasons.
  ///
  /// In pt_BR, this message translates to:
  /// **'Meus motivos'**
  String get myReasons;

  /// No description provided for @rememberReasons.
  ///
  /// In pt_BR, this message translates to:
  /// **'O que fez você começar? Reserve um momento para lembrar por que essa mudança importa para você.'**
  String get rememberReasons;

  /// No description provided for @trialFullAccess.
  ///
  /// In pt_BR, this message translates to:
  /// **'{days, plural, =1{1 dia grátis para usar o DesVape completo.} other{{days} dias grátis para usar o DesVape completo.}}'**
  String trialFullAccess(int days);

  /// No description provided for @startTrialDays.
  ///
  /// In pt_BR, this message translates to:
  /// **'{days, plural, =1{Começar 1 dia grátis} other{Começar {days} dias grátis}}'**
  String startTrialDays(int days);

  /// No description provided for @bestChoice.
  ///
  /// In pt_BR, this message translates to:
  /// **'Melhor escolha'**
  String get bestChoice;

  /// No description provided for @billingPreviewBadge.
  ///
  /// In pt_BR, this message translates to:
  /// **'Prévia · sem cobrança'**
  String get billingPreviewBadge;

  /// No description provided for @quarterlyPlan.
  ///
  /// In pt_BR, this message translates to:
  /// **'Trimestral'**
  String get quarterlyPlan;

  /// No description provided for @blockRemove.
  ///
  /// In pt_BR, this message translates to:
  /// **'Retirar peça'**
  String get blockRemove;

  /// No description provided for @blockOutside.
  ///
  /// In pt_BR, this message translates to:
  /// **'Fora da forma'**
  String get blockOutside;

  /// No description provided for @activityHubTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ocupar minha cabeça'**
  String get activityHubTitle;

  /// No description provided for @activityHubSubtitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Atividades rápidas para mudar o foco por alguns minutos.'**
  String get activityHubSubtitle;

  /// No description provided for @activityShortSession.
  ///
  /// In pt_BR, this message translates to:
  /// **'Uma partida curta'**
  String get activityShortSession;

  /// No description provided for @activityDuration.
  ///
  /// In pt_BR, this message translates to:
  /// **'Aproximadamente 2–4 minutos'**
  String get activityDuration;

  /// No description provided for @activityContinue.
  ///
  /// In pt_BR, this message translates to:
  /// **'Continuar jogando'**
  String get activityContinue;

  /// No description provided for @pathsTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Caminhos'**
  String get pathsTitle;

  /// No description provided for @pathsDescription.
  ///
  /// In pt_BR, this message translates to:
  /// **'Gire as peças e ligue a entrada à saída.'**
  String get pathsDescription;

  /// No description provided for @shapesTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Formas'**
  String get shapesTitle;

  /// No description provided for @shapesDescription.
  ///
  /// In pt_BR, this message translates to:
  /// **'Encaixe todas as peças na silhueta.'**
  String get shapesDescription;

  /// No description provided for @gardenTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Jardim de Pares'**
  String get gardenTitle;

  /// No description provided for @gardenDescription.
  ///
  /// In pt_BR, this message translates to:
  /// **'Encontre os pares e exercite a memória.'**
  String get gardenDescription;

  /// No description provided for @detailsTitle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Detalhes'**
  String get detailsTitle;

  /// No description provided for @detailsDescription.
  ///
  /// In pt_BR, this message translates to:
  /// **'Encontre objetos escondidos na cena.'**
  String get detailsDescription;

  /// No description provided for @activityUndo.
  ///
  /// In pt_BR, this message translates to:
  /// **'Desfazer'**
  String get activityUndo;

  /// No description provided for @activityReset.
  ///
  /// In pt_BR, this message translates to:
  /// **'Recomeçar'**
  String get activityReset;

  /// No description provided for @activityHint.
  ///
  /// In pt_BR, this message translates to:
  /// **'Dica'**
  String get activityHint;

  /// No description provided for @activitySkip.
  ///
  /// In pt_BR, this message translates to:
  /// **'Pular fase'**
  String get activitySkip;

  /// No description provided for @activityEntry.
  ///
  /// In pt_BR, this message translates to:
  /// **'Entrada'**
  String get activityEntry;

  /// No description provided for @activityExit.
  ///
  /// In pt_BR, this message translates to:
  /// **'Saída'**
  String get activityExit;

  /// No description provided for @activityPhase.
  ///
  /// In pt_BR, this message translates to:
  /// **'Fase {current}'**
  String activityPhase(int current);

  /// No description provided for @pathCell.
  ///
  /// In pt_BR, this message translates to:
  /// **'Peça na linha {row}, coluna {column}. Toque para girar.'**
  String pathCell(int row, int column);

  /// No description provided for @gardenPairs.
  ///
  /// In pt_BR, this message translates to:
  /// **'{found} de {total} pares encontrados'**
  String gardenPairs(int found, int total);

  /// No description provided for @activityRetry.
  ///
  /// In pt_BR, this message translates to:
  /// **'Tentar novamente'**
  String get activityRetry;

  /// No description provided for @activitySaveError.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível salvar agora. Seu progresso nesta tela foi mantido.'**
  String get activitySaveError;

  /// No description provided for @activityAssetError.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível abrir a cena.'**
  String get activityAssetError;

  /// No description provided for @activityLevels.
  ///
  /// In pt_BR, this message translates to:
  /// **'Fases'**
  String get activityLevels;

  /// No description provided for @activitySkipped.
  ///
  /// In pt_BR, this message translates to:
  /// **'Outro desafio, no seu ritmo.'**
  String get activitySkipped;

  /// No description provided for @activityComplete.
  ///
  /// In pt_BR, this message translates to:
  /// **'Fase concluída'**
  String get activityComplete;

  /// No description provided for @activityNext.
  ///
  /// In pt_BR, this message translates to:
  /// **'Próxima fase'**
  String get activityNext;

  /// No description provided for @activityFinishSession.
  ///
  /// In pt_BR, this message translates to:
  /// **'Encerrar por aqui'**
  String get activityFinishSession;

  /// No description provided for @activityCheckIn.
  ///
  /// In pt_BR, this message translates to:
  /// **'Como está a vontade agora?'**
  String get activityCheckIn;

  /// No description provided for @activityPassed.
  ///
  /// In pt_BR, this message translates to:
  /// **'Passou'**
  String get activityPassed;

  /// No description provided for @activityReduced.
  ///
  /// In pt_BR, this message translates to:
  /// **'Diminuiu'**
  String get activityReduced;

  /// No description provided for @activityStrong.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ainda está forte'**
  String get activityStrong;

  /// No description provided for @activityOneMore.
  ///
  /// In pt_BR, this message translates to:
  /// **'Continuar por mais uma fase'**
  String get activityOneMore;

  /// No description provided for @activityOtherGame.
  ///
  /// In pt_BR, this message translates to:
  /// **'Outro jogo'**
  String get activityOtherGame;

  /// No description provided for @detailsSceneLabel.
  ///
  /// In pt_BR, this message translates to:
  /// **'Cena ilustrada para explorar. Amplie para procurar os objetos.'**
  String get detailsSceneLabel;

  /// No description provided for @detailsZoom.
  ///
  /// In pt_BR, this message translates to:
  /// **'Amplie com dois dedos e explore a cena.'**
  String get detailsZoom;

  /// No description provided for @objectKey.
  ///
  /// In pt_BR, this message translates to:
  /// **'Chave'**
  String get objectKey;

  /// No description provided for @objectBlueCup.
  ///
  /// In pt_BR, this message translates to:
  /// **'Xícara azul'**
  String get objectBlueCup;

  /// No description provided for @objectScissors.
  ///
  /// In pt_BR, this message translates to:
  /// **'Tesoura'**
  String get objectScissors;

  /// No description provided for @objectWateringCan.
  ///
  /// In pt_BR, this message translates to:
  /// **'Regador'**
  String get objectWateringCan;

  /// No description provided for @objectButterfly.
  ///
  /// In pt_BR, this message translates to:
  /// **'Borboleta'**
  String get objectButterfly;

  /// No description provided for @objectApple.
  ///
  /// In pt_BR, this message translates to:
  /// **'Maçã'**
  String get objectApple;

  /// No description provided for @objectBird.
  ///
  /// In pt_BR, this message translates to:
  /// **'Pássaro'**
  String get objectBird;

  /// No description provided for @objectBook.
  ///
  /// In pt_BR, this message translates to:
  /// **'Livro'**
  String get objectBook;

  /// No description provided for @objectOchreBook.
  ///
  /// In pt_BR, this message translates to:
  /// **'Livro amarelo fechado'**
  String get objectOchreBook;

  /// No description provided for @objectWhiteCup.
  ///
  /// In pt_BR, this message translates to:
  /// **'Xícara branca'**
  String get objectWhiteCup;

  /// No description provided for @objectShell.
  ///
  /// In pt_BR, this message translates to:
  /// **'Concha'**
  String get objectShell;

  /// No description provided for @couldNotOpenThePage.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível abrir a página. Verifique sua conexão e tente novamente.'**
  String get couldNotOpenThePage;

  /// No description provided for @finishSigningInInYour.
  ///
  /// In pt_BR, this message translates to:
  /// **'Conclua o acesso no navegador. Se fechou ou cancelou, volte às opções abaixo.'**
  String get finishSigningInInYour;

  /// No description provided for @youCanceledSignInYou.
  ///
  /// In pt_BR, this message translates to:
  /// **'Você cancelou o acesso. Pode tentar novamente quando quiser.'**
  String get youCanceledSignInYou;

  /// No description provided for @couldNotOpenTheBrowser.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível abrir o navegador. Tente novamente ou use e-mail.'**
  String get couldNotOpenTheBrowser;

  /// No description provided for @thisSignInMethodIs.
  ///
  /// In pt_BR, this message translates to:
  /// **'Este método ainda não está configurado nesta versão. Continue com e-mail.'**
  String get thisSignInMethodIs;

  /// No description provided for @couldNotStartSignIn.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível iniciar o acesso. Tente novamente ou use e-mail.'**
  String get couldNotStartSignIn;

  /// No description provided for @couldNotVerifyTheSign.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível validar o retorno do login. Tente entrar novamente.'**
  String get couldNotVerifyTheSign;

  /// No description provided for @backToSignInOptions.
  ///
  /// In pt_BR, this message translates to:
  /// **'Voltar às opções de acesso'**
  String get backToSignInOptions;

  /// No description provided for @continueWithEmail.
  ///
  /// In pt_BR, this message translates to:
  /// **'Continuar com e-mail'**
  String get continueWithEmail;

  /// No description provided for @alreadyHaveAnAccountSign.
  ///
  /// In pt_BR, this message translates to:
  /// **'Já tem uma conta? Entrar'**
  String get alreadyHaveAnAccountSign;

  /// No description provided for @continueWithoutAnAccountDevelopment.
  ///
  /// In pt_BR, this message translates to:
  /// **'Continuar sem conta • desenvolvimento'**
  String get continueWithoutAnAccountDevelopment;

  /// No description provided for @cancelPasswordRecovery.
  ///
  /// In pt_BR, this message translates to:
  /// **'Cancelar recuperação'**
  String get cancelPasswordRecovery;

  /// No description provided for @deleteAccount.
  ///
  /// In pt_BR, this message translates to:
  /// **'Excluir conta'**
  String get deleteAccount;

  /// No description provided for @yourAccountProfilePhotoAnd.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sua conta, perfil, foto e jornada sincronizada serão excluídos. A jornada, motivos e registros desta conta neste aparelho serão apagados. Isso não pode ser desfeito. Dados locais em outros aparelhos precisam ser apagados lá.'**
  String get yourAccountProfilePhotoAnd;

  /// No description provided for @deletingYourAccountDoesNot.
  ///
  /// In pt_BR, this message translates to:
  /// **'Excluir a conta não cancela uma assinatura da loja. Cancele-a nos ajustes de assinaturas antes de continuar.'**
  String get deletingYourAccountDoesNot;

  /// No description provided for @iUnderstandAndWantTo.
  ///
  /// In pt_BR, this message translates to:
  /// **'Entendo e quero excluir permanentemente'**
  String get iUnderstandAndWantTo;

  /// No description provided for @deleting.
  ///
  /// In pt_BR, this message translates to:
  /// **'Excluindo…'**
  String get deleting;

  /// No description provided for @finishCleanupOnThisDevice.
  ///
  /// In pt_BR, this message translates to:
  /// **'Concluir limpeza neste aparelho'**
  String get finishCleanupOnThisDevice;

  /// No description provided for @deletePermanently.
  ///
  /// In pt_BR, this message translates to:
  /// **'Excluir permanentemente'**
  String get deletePermanently;

  /// No description provided for @yourAccountWasDeletedFrom.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sua conta foi excluída no servidor, mas falta concluir a limpeza deste aparelho ou encerrar a sessão. Toque em concluir para tentar novamente.'**
  String get yourAccountWasDeletedFrom;

  /// No description provided for @deletingAnAppleLinkedAccount.
  ///
  /// In pt_BR, this message translates to:
  /// **'A exclusão de contas Apple ainda depende da revogação da autorização no servidor. Nada foi excluído por esta solicitação.'**
  String get deletingAnAppleLinkedAccount;

  /// No description provided for @deletionDidNotFinishYour.
  ///
  /// In pt_BR, this message translates to:
  /// **'A exclusão não foi concluída. Sua foto pode já ter sido removida, mas a conta e os registros locais foram preservados. Tente novamente.'**
  String get deletionDidNotFinishYour;

  /// No description provided for @couldNotConfirmDeletionWith.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível confirmar a exclusão com esta sessão. Seus dados locais não foram apagados. Entre novamente ou procure o suporte.'**
  String get couldNotConfirmDeletionWith;

  /// No description provided for @couldNotConfirmDeletionYour.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível confirmar a exclusão. Seus dados locais foram preservados. Verifique sua conexão e tente novamente.'**
  String get couldNotConfirmDeletionYour;

  /// No description provided for @continueWithApple.
  ///
  /// In pt_BR, this message translates to:
  /// **'Continuar com Apple'**
  String get continueWithApple;

  /// No description provided for @continueWithGoogle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Continuar com Google'**
  String get continueWithGoogle;

  /// No description provided for @togetherAtOurOwnPace.
  ///
  /// In pt_BR, this message translates to:
  /// **'Juntos, cada um no seu ritmo.'**
  String get togetherAtOurOwnPace;

  /// No description provided for @beTheFirstToJoin.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seja a primeira pessoa a participar.'**
  String get beTheFirstToJoin;

  /// No description provided for @confirmYourParticipation.
  ///
  /// In pt_BR, this message translates to:
  /// **'Confirme sua participação'**
  String get confirmYourParticipation;

  /// No description provided for @joinIfYouWant.
  ///
  /// In pt_BR, this message translates to:
  /// **'Participe se quiser'**
  String get joinIfYouWant;

  /// No description provided for @yourProfileWillReappearAfter.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu perfil volta a aparecer após o aceite. Sua identificação e foto compartilhada serão mantidas.'**
  String get yourProfileWillReappearAfter;

  /// No description provided for @otherParticipantsWillSeeYour.
  ///
  /// In pt_BR, this message translates to:
  /// **'Outros participantes verão seu pinguim, posição, XP semanal e geral e a identificação que você escolher.'**
  String get otherParticipantsWillSeeYour;

  /// No description provided for @eachCoinEarnedFromActivities.
  ///
  /// In pt_BR, this message translates to:
  /// **'Cada moeda ganha em atividades vale 1 XP. Compras não reduzem o XP. Consumo, abstinência e outros registros da jornada ficam privados.'**
  String get eachCoinEarnedFromActivities;

  /// No description provided for @useMyDisplayName.
  ///
  /// In pt_BR, this message translates to:
  /// **'Usar meu nome de exibição'**
  String get useMyDisplayName;

  /// No description provided for @whenThisIsOffYou.
  ///
  /// In pt_BR, this message translates to:
  /// **'Se desativado, você aparece como Pinguim e um código. Alterações no seu nome passam pelo filtro antes de aparecer.'**
  String get whenThisIsOffYou;

  /// No description provided for @showMyPhoto.
  ///
  /// In pt_BR, this message translates to:
  /// **'Mostrar minha foto'**
  String get showMyPhoto;

  /// No description provided for @sendsACopyOfThis.
  ///
  /// In pt_BR, this message translates to:
  /// **'Envia uma cópia desta foto para revisão. Se aprovada, fica visível até você sair.'**
  String get sendsACopyOfThis;

  /// No description provided for @yourAvatarWillBeThe.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu avatar será o pinguim.'**
  String get yourAvatarWillBeThe;

  /// No description provided for @iAmOrOlder.
  ///
  /// In pt_BR, this message translates to:
  /// **'Tenho 18 anos ou mais.'**
  String get iAmOrOlder;

  /// No description provided for @iAgreeToShareThis.
  ///
  /// In pt_BR, this message translates to:
  /// **'Concordo em compartilhar esses dados com a comunidade.'**
  String get iAgreeToShareThis;

  /// No description provided for @communityRulesVersionArg.
  ///
  /// In pt_BR, this message translates to:
  /// **'Regras da comunidade · versão {arg1}'**
  String communityRulesVersionArg(Object arg1);

  /// No description provided for @onlyUseANameAnd.
  ///
  /// In pt_BR, this message translates to:
  /// **'Use apenas nome e foto que você tenha direito de compartilhar. Respeite as outras pessoas. Não publique conteúdo ofensivo, discriminatório, sexual, violento ou ilegal, não divulgue dados de terceiros, não se passe por outra pessoa e não manipule o ranking. Fotos passam por revisão. Você pode denunciar ou bloquear perfis. A moderação pode remover fotos ou suspender a participação.'**
  String get onlyUseANameAnd;

  /// No description provided for @iHaveReadAndAccept.
  ///
  /// In pt_BR, this message translates to:
  /// **'Li e aceito as regras da comunidade.'**
  String get iHaveReadAndAccept;

  /// No description provided for @confirming.
  ///
  /// In pt_BR, this message translates to:
  /// **'Confirmando…'**
  String get confirming;

  /// No description provided for @confirmParticipation.
  ///
  /// In pt_BR, this message translates to:
  /// **'Confirmar participação'**
  String get confirmParticipation;

  /// No description provided for @joinTheCommunity.
  ///
  /// In pt_BR, this message translates to:
  /// **'Participar da comunidade'**
  String get joinTheCommunity;

  /// No description provided for @leaveTheCommunity.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sair da comunidade'**
  String get leaveTheCommunity;

  /// No description provided for @youCanLeaveAtAny.
  ///
  /// In pt_BR, this message translates to:
  /// **'Você pode sair a qualquer momento. Seu perfil deixará de aparecer e suas moedas serão preservadas.'**
  String get youCanLeaveAtAny;

  /// No description provided for @signInToJoinThe.
  ///
  /// In pt_BR, this message translates to:
  /// **'Entre na sua conta para participar da comunidade.'**
  String get signInToJoinThe;

  /// No description provided for @yourSessionHasExpiredSign.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sua sessão expirou. Entre novamente.'**
  String get yourSessionHasExpiredSign;

  /// No description provided for @tooManyAttemptsWaitA.
  ///
  /// In pt_BR, this message translates to:
  /// **'Muitas tentativas. Aguarde um pouco e tente novamente.'**
  String get tooManyAttemptsWaitA;

  /// No description provided for @thisProfileIsNoLonger.
  ///
  /// In pt_BR, this message translates to:
  /// **'Este perfil não está mais disponível.'**
  String get thisProfileIsNoLonger;

  /// No description provided for @participationSuspended.
  ///
  /// In pt_BR, this message translates to:
  /// **'Participação suspensa.'**
  String get participationSuspended;

  /// No description provided for @acceptTheRulesToJoin.
  ///
  /// In pt_BR, this message translates to:
  /// **'Aceite as regras para participar da comunidade.'**
  String get acceptTheRulesToJoin;

  /// No description provided for @updateTheAppToRead.
  ///
  /// In pt_BR, this message translates to:
  /// **'Atualize o aplicativo para ler e aceitar as regras atuais.'**
  String get updateTheAppToRead;

  /// No description provided for @yourDisplayNameCannotBe.
  ///
  /// In pt_BR, this message translates to:
  /// **'O nome do seu perfil não está disponível para uso na comunidade. Escolha a identificação gerada ou ajuste o nome no Perfil.'**
  String get yourDisplayNameCannotBe;

  /// No description provided for @theCommunityIsCurrentlyUnavailable.
  ///
  /// In pt_BR, this message translates to:
  /// **'A comunidade está indisponível no momento.'**
  String get theCommunityIsCurrentlyUnavailable;

  /// No description provided for @leaveTheCommunity75.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sair da comunidade?'**
  String get leaveTheCommunity75;

  /// No description provided for @yourProfileWillBeRemoved.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu perfil sai do ranking e a foto compartilhada é apagada. Suas moedas e seu XP continuam com você.'**
  String get yourProfileWillBeRemoved;

  /// No description provided for @leave.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sair'**
  String get leave;

  /// No description provided for @couldNotConfirmThatYou.
  ///
  /// In pt_BR, this message translates to:
  /// **'Saída não confirmada. {arg1}'**
  String couldNotConfirmThatYou(Object arg1);

  /// No description provided for @yourParticipationWasSuspendedBy.
  ///
  /// In pt_BR, this message translates to:
  /// **'Participação suspensa pela moderação.'**
  String get yourParticipationWasSuspendedBy;

  /// No description provided for @youAreNotAMember.
  ///
  /// In pt_BR, this message translates to:
  /// **'Você não participa da comunidade.'**
  String get youAreNotAMember;

  /// No description provided for @weekly82.
  ///
  /// In pt_BR, this message translates to:
  /// **'Semanal'**
  String get weekly82;

  /// No description provided for @allTime.
  ///
  /// In pt_BR, this message translates to:
  /// **'Geral'**
  String get allTime;

  /// No description provided for @rankings.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ranking'**
  String get rankings;

  /// No description provided for @youGotHereFirstNew.
  ///
  /// In pt_BR, this message translates to:
  /// **'Você chegou primeiro. Novos participantes aparecerão aqui.'**
  String get youGotHereFirstNew;

  /// No description provided for @showMore.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ver mais'**
  String get showMore;

  /// No description provided for @yourRank.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sua posição'**
  String get yourRank;

  /// No description provided for @resetsOnMondayAtUtc.
  ///
  /// In pt_BR, this message translates to:
  /// **'Reinicia na segunda-feira, às 00h UTC.'**
  String get resetsOnMondayAtUtc;

  /// No description provided for @allXpEarnedSoFar.
  ///
  /// In pt_BR, this message translates to:
  /// **'Todo o XP acumulado. Compras não descontam XP.'**
  String get allXpEarnedSoFar;

  /// No description provided for @blockParticipant.
  ///
  /// In pt_BR, this message translates to:
  /// **'Bloquear participante?'**
  String get blockParticipant;

  /// No description provided for @neitherOfYouWillSee.
  ///
  /// In pt_BR, this message translates to:
  /// **'Vocês deixarão de ver os perfis um do outro e de aparecer nos respectivos rankings.'**
  String get neitherOfYouWillSee;

  /// No description provided for @block.
  ///
  /// In pt_BR, this message translates to:
  /// **'Bloquear'**
  String get block;

  /// No description provided for @participantBlocked.
  ///
  /// In pt_BR, this message translates to:
  /// **'Participante bloqueado.'**
  String get participantBlocked;

  /// No description provided for @reportSentForReview.
  ///
  /// In pt_BR, this message translates to:
  /// **'Denúncia enviada para análise.'**
  String get reportSentForReview;

  /// No description provided for @backToTheCommunity.
  ///
  /// In pt_BR, this message translates to:
  /// **'Voltar à comunidade'**
  String get backToTheCommunity;

  /// No description provided for @publicProfile.
  ///
  /// In pt_BR, this message translates to:
  /// **'Perfil público'**
  String get publicProfile;

  /// No description provided for @reportParticipant.
  ///
  /// In pt_BR, this message translates to:
  /// **'Denunciar participante'**
  String get reportParticipant;

  /// No description provided for @impersonation.
  ///
  /// In pt_BR, this message translates to:
  /// **'Identidade falsa'**
  String get impersonation;

  /// No description provided for @inappropriateName.
  ///
  /// In pt_BR, this message translates to:
  /// **'Nome inadequado'**
  String get inappropriateName;

  /// No description provided for @inappropriatePhoto.
  ///
  /// In pt_BR, this message translates to:
  /// **'Foto inadequada'**
  String get inappropriatePhoto;

  /// No description provided for @possiblyUnderage.
  ///
  /// In pt_BR, this message translates to:
  /// **'Possível menor de idade'**
  String get possiblyUnderage;

  /// No description provided for @spamOrAbuse.
  ///
  /// In pt_BR, this message translates to:
  /// **'Spam ou abuso'**
  String get spamOrAbuse;

  /// No description provided for @report.
  ///
  /// In pt_BR, this message translates to:
  /// **'Denunciar'**
  String get report;

  /// No description provided for @participantSPhoto.
  ///
  /// In pt_BR, this message translates to:
  /// **'Foto do participante'**
  String get participantSPhoto;

  /// No description provided for @communityMember.
  ///
  /// In pt_BR, this message translates to:
  /// **'Membro da comunidade'**
  String get communityMember;

  /// No description provided for @penguinCompanion.
  ///
  /// In pt_BR, this message translates to:
  /// **'Pinguim companheiro'**
  String get penguinCompanion;

  /// No description provided for @loadingProfile.
  ///
  /// In pt_BR, this message translates to:
  /// **'Carregando perfil'**
  String get loadingProfile;

  /// No description provided for @weeklyXp.
  ///
  /// In pt_BR, this message translates to:
  /// **'XP semanal'**
  String get weeklyXp;

  /// No description provided for @totalXp.
  ///
  /// In pt_BR, this message translates to:
  /// **'XP total'**
  String get totalXp;

  /// No description provided for @thisWeek.
  ///
  /// In pt_BR, this message translates to:
  /// **'Na semana'**
  String get thisWeek;

  /// No description provided for @allTime112.
  ///
  /// In pt_BR, this message translates to:
  /// **'No geral'**
  String get allTime112;

  /// No description provided for @equippedItem.
  ///
  /// In pt_BR, this message translates to:
  /// **'Peça equipada'**
  String get equippedItem;

  /// No description provided for @equippedItems.
  ///
  /// In pt_BR, this message translates to:
  /// **'Peças equipadas'**
  String get equippedItems;

  /// No description provided for @yourBreaksAndTriggers.
  ///
  /// In pt_BR, this message translates to:
  /// **'Suas pausas e gatilhos'**
  String get yourBreaksAndTriggers;

  /// No description provided for @yourTriggersLastDays.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seus gatilhos • últimos 7 dias'**
  String get yourTriggersLastDays;

  /// No description provided for @outOfArgEntriesWith.
  ///
  /// In pt_BR, this message translates to:
  /// **'Dos {arg1} registros com gatilho informado.'**
  String outOfArgEntriesWith(Object arg1);

  /// No description provided for @argWasYourMostFrequent.
  ///
  /// In pt_BR, this message translates to:
  /// **'{arg1} foi seu gatilho mais frequente nos últimos 7 dias.'**
  String argWasYourMostFrequent(Object arg1);

  /// No description provided for @yourCravingEasedInArg.
  ///
  /// In pt_BR, this message translates to:
  /// **'Em {arg1} das últimas {arg2} pausas, a vontade diminuiu.'**
  String yourCravingEasedInArg(Object arg1, Object arg2);

  /// No description provided for @breaksWithBeforeAndAfter.
  ///
  /// In pt_BR, this message translates to:
  /// **'Pausas com respostas antes e depois, nos últimos 30 dias.'**
  String get breaksWithBeforeAndAfter;

  /// No description provided for @mild.
  ///
  /// In pt_BR, this message translates to:
  /// **'Leve'**
  String get mild;

  /// No description provided for @moderate.
  ///
  /// In pt_BR, this message translates to:
  /// **'Média'**
  String get moderate;

  /// No description provided for @strong.
  ///
  /// In pt_BR, this message translates to:
  /// **'Forte'**
  String get strong;

  /// No description provided for @boredom.
  ///
  /// In pt_BR, this message translates to:
  /// **'Tédio'**
  String get boredom;

  /// No description provided for @anxiety.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ansiedade'**
  String get anxiety;

  /// No description provided for @stress.
  ///
  /// In pt_BR, this message translates to:
  /// **'Estresse'**
  String get stress;

  /// No description provided for @afterEating.
  ///
  /// In pt_BR, this message translates to:
  /// **'Depois de comer'**
  String get afterEating;

  /// No description provided for @withFriends.
  ///
  /// In pt_BR, this message translates to:
  /// **'Com amigos'**
  String get withFriends;

  /// No description provided for @workOrStudy.
  ///
  /// In pt_BR, this message translates to:
  /// **'Trabalho/estudo'**
  String get workOrStudy;

  /// No description provided for @habit.
  ///
  /// In pt_BR, this message translates to:
  /// **'Hábito automático'**
  String get habit;

  /// No description provided for @other.
  ///
  /// In pt_BR, this message translates to:
  /// **'Outro'**
  String get other;

  /// No description provided for @skip.
  ///
  /// In pt_BR, this message translates to:
  /// **'Pular'**
  String get skip;

  /// No description provided for @yourPuffWasLoggedCould.
  ///
  /// In pt_BR, this message translates to:
  /// **'O puff foi salvo. Não foi possível guardar o gatilho.'**
  String get yourPuffWasLoggedCould;

  /// No description provided for @yourPuffIsSavedTry.
  ///
  /// In pt_BR, this message translates to:
  /// **'O puff está salvo. Tente o gatilho novamente ou pule.'**
  String get yourPuffIsSavedTry;

  /// No description provided for @whatTriggeredItThisTime.
  ///
  /// In pt_BR, this message translates to:
  /// **'O que mais pesou agora?'**
  String get whatTriggeredItThisTime;

  /// No description provided for @yourCravingEased.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sua vontade diminuiu.'**
  String get yourCravingEased;

  /// No description provided for @couldNotSaveTryAgain.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível salvar. Tente novamente.'**
  String get couldNotSaveTryAgain;

  /// No description provided for @howDoYouFeelNow.
  ///
  /// In pt_BR, this message translates to:
  /// **'E agora?'**
  String get howDoYouFeelNow;

  /// No description provided for @breakComplete.
  ///
  /// In pt_BR, this message translates to:
  /// **'Pausa concluída'**
  String get breakComplete;

  /// No description provided for @trySavingTheBreakAgain.
  ///
  /// In pt_BR, this message translates to:
  /// **'Tentar salvar pausa novamente'**
  String get trySavingTheBreakAgain;

  /// No description provided for @balanceArgCoinsPlusArg.
  ///
  /// In pt_BR, this message translates to:
  /// **'Saldo de {arg1} moedas. Mais {arg2} moedas.'**
  String balanceArgCoinsPlusArg(Object arg1, Object arg2);

  /// No description provided for @balanceArgCoins.
  ///
  /// In pt_BR, this message translates to:
  /// **'Saldo de {arg1} moedas'**
  String balanceArgCoins(Object arg1);

  /// No description provided for @customizeYourPenguin.
  ///
  /// In pt_BR, this message translates to:
  /// **'Personalizar pinguim'**
  String get customizeYourPenguin;

  /// No description provided for @dailyMissions.
  ///
  /// In pt_BR, this message translates to:
  /// **'Missões diárias'**
  String get dailyMissions;

  /// No description provided for @loadingMissions.
  ///
  /// In pt_BR, this message translates to:
  /// **'Carregando missões'**
  String get loadingMissions;

  /// No description provided for @refreshMissions.
  ///
  /// In pt_BR, this message translates to:
  /// **'Atualizar missões'**
  String get refreshMissions;

  /// No description provided for @solveAPuzzle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Resolver um puzzle'**
  String get solveAPuzzle;

  /// No description provided for @completeABreak.
  ///
  /// In pt_BR, this message translates to:
  /// **'Completar uma pausa'**
  String get completeABreak;

  /// No description provided for @doBothActivities.
  ///
  /// In pt_BR, this message translates to:
  /// **'Fazer as duas atividades'**
  String get doBothActivities;

  /// No description provided for @showingTheLastConfirmedProgress.
  ///
  /// In pt_BR, this message translates to:
  /// **'Exibindo o último progresso confirmado.'**
  String get showingTheLastConfirmedProgress;

  /// No description provided for @complete.
  ///
  /// In pt_BR, this message translates to:
  /// **'Concluída'**
  String get complete;

  /// No description provided for @myPenguin.
  ///
  /// In pt_BR, this message translates to:
  /// **'Meu pinguim'**
  String get myPenguin;

  /// No description provided for @signInToOpenThe.
  ///
  /// In pt_BR, this message translates to:
  /// **'Entre na sua conta para acessar a loja e o guarda-roupa.'**
  String get signInToOpenThe;

  /// No description provided for @head.
  ///
  /// In pt_BR, this message translates to:
  /// **'Cabeça'**
  String get head;

  /// No description provided for @face.
  ///
  /// In pt_BR, this message translates to:
  /// **'Rosto'**
  String get face;

  /// No description provided for @neck.
  ///
  /// In pt_BR, this message translates to:
  /// **'Pescoço'**
  String get neck;

  /// No description provided for @beard.
  ///
  /// In pt_BR, this message translates to:
  /// **'Barba'**
  String get beard;

  /// No description provided for @buyArg.
  ///
  /// In pt_BR, this message translates to:
  /// **'Comprar {arg1}?'**
  String buyArg(Object arg1);

  /// No description provided for @thisCostsArgCoinsThe.
  ///
  /// In pt_BR, this message translates to:
  /// **'Serão usadas {arg1} moedas. A peça ficará no seu guarda-roupa.'**
  String thisCostsArgCoinsThe(Object arg1);

  /// No description provided for @confirmPurchase.
  ///
  /// In pt_BR, this message translates to:
  /// **'Confirmar compra'**
  String get confirmPurchase;

  /// No description provided for @itemAddedToYourWardrobe.
  ///
  /// In pt_BR, this message translates to:
  /// **'Peça adicionada ao guarda-roupa.'**
  String get itemAddedToYourWardrobe;

  /// No description provided for @couldNotFinishRefreshBefore.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível concluir. Atualize antes de tentar de novo.'**
  String get couldNotFinishRefreshBefore;

  /// No description provided for @itemRemoved.
  ///
  /// In pt_BR, this message translates to:
  /// **'Peça removida.'**
  String get itemRemoved;

  /// No description provided for @itemEquipped.
  ///
  /// In pt_BR, this message translates to:
  /// **'Peça equipada.'**
  String get itemEquipped;

  /// No description provided for @shop.
  ///
  /// In pt_BR, this message translates to:
  /// **'Loja'**
  String get shop;

  /// No description provided for @wardrobe.
  ///
  /// In pt_BR, this message translates to:
  /// **'Guarda-roupa'**
  String get wardrobe;

  /// No description provided for @refreshingAccessories.
  ///
  /// In pt_BR, this message translates to:
  /// **'Atualizando acessórios'**
  String get refreshingAccessories;

  /// No description provided for @sessionUnavailableCheckThatYou.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sessão indisponível. Confira se sua conta está conectada.'**
  String get sessionUnavailableCheckThatYou;

  /// No description provided for @connectionUnavailableRefreshToBuy.
  ///
  /// In pt_BR, this message translates to:
  /// **'Conexão indisponível. Atualize para comprar ou equipar.'**
  String get connectionUnavailableRefreshToBuy;

  /// No description provided for @couldNotRefreshYourItems.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível atualizar suas peças.'**
  String get couldNotRefreshYourItems;

  /// No description provided for @theShopHasNoAccessories.
  ///
  /// In pt_BR, this message translates to:
  /// **'A loja ainda está sem acessórios.'**
  String get theShopHasNoAccessories;

  /// No description provided for @yourWardrobeIsEmptyTry.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu guarda-roupa está vazio. Experimente uma peça na loja.'**
  String get yourWardrobeIsEmptyTry;

  /// No description provided for @youDoNotHaveEnough.
  ///
  /// In pt_BR, this message translates to:
  /// **'Saldo insuficiente para esta peça.'**
  String get youDoNotHaveEnough;

  /// No description provided for @thePriceChangedCheckThe.
  ///
  /// In pt_BR, this message translates to:
  /// **'O preço mudou. Confira o valor atualizado.'**
  String get thePriceChangedCheckThe;

  /// No description provided for @thisItemIsNoLonger.
  ///
  /// In pt_BR, this message translates to:
  /// **'Esta peça saiu da loja.'**
  String get thisItemIsNoLonger;

  /// No description provided for @thisItemIsAlreadyIn.
  ///
  /// In pt_BR, this message translates to:
  /// **'Esta peça já está no seu guarda-roupa.'**
  String get thisItemIsAlreadyIn;

  /// No description provided for @yourPenguinIsAlreadyWearing.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu pinguim já está com essa combinação.'**
  String get yourPenguinIsAlreadyWearing;

  /// No description provided for @yourSessionChangedCheckYour.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sua sessão mudou. Confira sua conta.'**
  String get yourSessionChangedCheckYour;

  /// No description provided for @noConnectionToConfirmRefresh.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sem conexão para confirmar. Atualize para verificar.'**
  String get noConnectionToConfirmRefresh;

  /// No description provided for @couldNotFinishRefreshAnd.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível concluir. Atualize e tente novamente.'**
  String get couldNotFinishRefreshAnd;

  /// No description provided for @balanceUnavailable.
  ///
  /// In pt_BR, this message translates to:
  /// **'Saldo indisponível'**
  String get balanceUnavailable;

  /// No description provided for @tapAnItemToTry.
  ///
  /// In pt_BR, this message translates to:
  /// **'Toque em uma peça para experimentar'**
  String get tapAnItemToTry;

  /// No description provided for @equipped.
  ///
  /// In pt_BR, this message translates to:
  /// **'Equipado'**
  String get equipped;

  /// No description provided for @updateTheApp.
  ///
  /// In pt_BR, this message translates to:
  /// **'Atualize o aplicativo'**
  String get updateTheApp;

  /// No description provided for @inWardrobe.
  ///
  /// In pt_BR, this message translates to:
  /// **'No guarda-roupa'**
  String get inWardrobe;

  /// No description provided for @coinShort.
  ///
  /// In pt_BR, this message translates to:
  /// **'Falta 1 moeda'**
  String get coinShort;

  /// No description provided for @argCoinsShort.
  ///
  /// In pt_BR, this message translates to:
  /// **'Faltam {arg1} moedas'**
  String argCoinsShort(Object arg1);

  /// No description provided for @remove.
  ///
  /// In pt_BR, this message translates to:
  /// **'Remover'**
  String get remove;

  /// No description provided for @equip.
  ///
  /// In pt_BR, this message translates to:
  /// **'Equipar'**
  String get equip;

  /// No description provided for @buy.
  ///
  /// In pt_BR, this message translates to:
  /// **'Comprar'**
  String get buy;

  /// No description provided for @closeSelection.
  ///
  /// In pt_BR, this message translates to:
  /// **'Fechar seleção'**
  String get closeSelection;

  /// No description provided for @owned.
  ///
  /// In pt_BR, this message translates to:
  /// **'Adquirido'**
  String get owned;

  /// No description provided for @refresh.
  ///
  /// In pt_BR, this message translates to:
  /// **'Atualizar'**
  String get refresh;

  /// No description provided for @syncingYourJourney.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sincronizando jornada…'**
  String get syncingYourJourney;

  /// No description provided for @syncNow.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sincronizar agora'**
  String get syncNow;

  /// No description provided for @restoreAndSyncYourJourney.
  ///
  /// In pt_BR, this message translates to:
  /// **'Restaurar e sincronizar jornada'**
  String get restoreAndSyncYourJourney;

  /// No description provided for @turnOnJourneySync.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ativar sincronização da jornada'**
  String get turnOnJourneySync;

  /// No description provided for @syncYourJourney.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sincronizar sua jornada?'**
  String get syncYourJourney;

  /// No description provided for @yourSupabaseAccountWillStore.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sua conta no Supabase guardará metas, estimativas de gasto, consumo e horários, abstinência, atividades e resultados, aparência, avatar e som. Motivos, gatilhos e intensidades ficam neste aparelho.\n\nRegistros de aparelhos diferentes serão somados. Vale a primeira meta salva na conta. Ao pausar, os dados já enviados continuam na conta e as mudanças locais aguardam a retomada.'**
  String get yourSupabaseAccountWillStore;

  /// No description provided for @turnOn.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ativar'**
  String get turnOn;

  /// No description provided for @syncPendingYourLocalData.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sincronização pendente. Seus dados locais estão disponíveis. Vamos tentar de novo.'**
  String get syncPendingYourLocalData;

  /// No description provided for @couldNotTurnOnSync.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível ativar a sincronização. Tente novamente.'**
  String get couldNotTurnOnSync;

  /// No description provided for @noJourneyWasFoundYou.
  ///
  /// In pt_BR, this message translates to:
  /// **'Nenhuma jornada encontrada. Você pode começar abaixo.'**
  String get noJourneyWasFoundYou;

  /// No description provided for @journeySynced.
  ///
  /// In pt_BR, this message translates to:
  /// **'Jornada sincronizada.'**
  String get journeySynced;

  /// No description provided for @pauseOnThisDevice.
  ///
  /// In pt_BR, this message translates to:
  /// **'Pausar neste aparelho'**
  String get pauseOnThisDevice;

  /// No description provided for @puzzle.
  ///
  /// In pt_BR, this message translates to:
  /// **'Puzzle'**
  String get puzzle;

  /// No description provided for @breathing.
  ///
  /// In pt_BR, this message translates to:
  /// **'Respiração'**
  String get breathing;

  /// No description provided for @duringTheGuidedBreakThe.
  ///
  /// In pt_BR, this message translates to:
  /// **'Na pausa guiada, o círculo ajuda a acompanhar a respiração. Experimente no seu ritmo.'**
  String get duringTheGuidedBreakThe;

  /// No description provided for @atYourOwnPace.
  ///
  /// In pt_BR, this message translates to:
  /// **'No seu ritmo'**
  String get atYourOwnPace;

  /// No description provided for @wellDone.
  ///
  /// In pt_BR, this message translates to:
  /// **'Muito bem'**
  String get wellDone;

  /// No description provided for @breatheIn240.
  ///
  /// In pt_BR, this message translates to:
  /// **'Inspire'**
  String get breatheIn240;

  /// No description provided for @breatheOut241.
  ///
  /// In pt_BR, this message translates to:
  /// **'Solte o ar'**
  String get breatheOut241;

  /// No description provided for @replayPreview.
  ///
  /// In pt_BR, this message translates to:
  /// **'Repetir prévia'**
  String get replayPreview;

  /// No description provided for @pathCompleteInYourJourney.
  ///
  /// In pt_BR, this message translates to:
  /// **'Caminho completo! Na jornada, você pode seguir para outro desafio quando quiser.'**
  String get pathCompleteInYourJourney;

  /// No description provided for @turnTheMiddlePieceTo.
  ///
  /// In pt_BR, this message translates to:
  /// **'Gire a peça do meio para ligar as setas. Na jornada, há sempre uma nova fase, sem limite de tempo.'**
  String get turnTheMiddlePieceTo;

  /// No description provided for @optionalPreviewItDoesNot.
  ///
  /// In pt_BR, this message translates to:
  /// **'Prévia opcional. Não registra atividade nem dá moedas.'**
  String get optionalPreviewItDoesNot;

  /// No description provided for @solvingAPuzzleEarnsArg.
  ///
  /// In pt_BR, this message translates to:
  /// **'Resolver um puzzle vale {arg1} moedas na missão do dia.'**
  String solvingAPuzzleEarnsArg(Object arg1);

  /// No description provided for @solvePuzzlesAndTakeBreaks.
  ///
  /// In pt_BR, this message translates to:
  /// **'Resolva puzzles e faça pausas para ganhar moedas e trocar por acessórios.'**
  String get solvePuzzlesAndTakeBreaks;

  /// No description provided for @feelFreeToTryThings.
  ///
  /// In pt_BR, this message translates to:
  /// **'Você pode experimentar à vontade nesta prévia.'**
  String get feelFreeToTryThings;

  /// No description provided for @yourDailyTarget.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sua meta diária'**
  String get yourDailyTarget;

  /// No description provided for @yourVapeFreeTime.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu tempo sem vape'**
  String get yourVapeFreeTime;

  /// No description provided for @aimForArgFewerPuffs.
  ///
  /// In pt_BR, this message translates to:
  /// **'Meta de {arg1} a menos por dia.'**
  String aimForArgFewerPuffs(Object arg1);

  /// No description provided for @adjustThePuffLimitBelow.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ajuste o limite de puffs abaixo.'**
  String get adjustThePuffLimitBelow;

  /// No description provided for @whenYouFinish.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ao concluir'**
  String get whenYouFinish;

  /// No description provided for @yourTimerStartsWhenYou.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu contador começa ao concluir a configuração. Seu histórico fica salvo, mesmo se você recomeçar.'**
  String get yourTimerStartsWhenYou;

  /// No description provided for @noticingWhenYouVapeIs.
  ///
  /// In pt_BR, this message translates to:
  /// **'Perceber quando você usa o vape é um passo para retomar suas escolhas.'**
  String get noticingWhenYouVapeIs;

  /// No description provided for @ifYouWantToTrack.
  ///
  /// In pt_BR, this message translates to:
  /// **'Se quiser acompanhar seus gastos, volte à etapa de consumo e informe o valor de uma compra.'**
  String get ifYouWantToTrack;

  /// No description provided for @seeHowMuchVapingCosts.
  ///
  /// In pt_BR, this message translates to:
  /// **'Veja quanto o vape representa no seu orçamento a cada mês.'**
  String get seeHowMuchVapingCosts;

  /// No description provided for @whenACravingHitsThink.
  ///
  /// In pt_BR, this message translates to:
  /// **'Quando bater a vontade, lembre de quem você quer ter por perto.'**
  String get whenACravingHitsThink;

  /// No description provided for @setAsideAMomentIn.
  ///
  /// In pt_BR, this message translates to:
  /// **'Reserve um momento do seu dia para cuidar de você.'**
  String get setAsideAMomentIn;

  /// No description provided for @useTodaySEstimateAs.
  ///
  /// In pt_BR, this message translates to:
  /// **'Use a estimativa de hoje como referência para acompanhar seu progresso.'**
  String get useTodaySEstimateAs;

  /// No description provided for @logWhenYouVapeTo.
  ///
  /// In pt_BR, this message translates to:
  /// **'Registre quando usar o vape para perceber em quais momentos ele entra na rotina.'**
  String get logWhenYouVapeTo;

  /// No description provided for @trackYourEstimatedSpendingIn.
  ///
  /// In pt_BR, this message translates to:
  /// **'Acompanhe a estimativa de gastos na aba Progresso.'**
  String get trackYourEstimatedSpendingIn;

  /// No description provided for @useYourEntriesToSee.
  ///
  /// In pt_BR, this message translates to:
  /// **'Use seus registros para perceber como o consumo muda ao longo do tempo.'**
  String get useYourEntriesToSee;

  /// No description provided for @spendYourBreakDoingSomething.
  ///
  /// In pt_BR, this message translates to:
  /// **'Passe a pausa fazendo algo com alguém que você quer ter por perto.'**
  String get spendYourBreakDoingSomething;

  /// No description provided for @takeABreakDuringThe.
  ///
  /// In pt_BR, this message translates to:
  /// **'Separe uma pausa do dia para observar como você se sente.'**
  String get takeABreakDuringThe;

  /// No description provided for @useYourEntriesToFollow.
  ///
  /// In pt_BR, this message translates to:
  /// **'Use seus registros para acompanhar pequenas mudanças ao longo dos dias.'**
  String get useYourEntriesToFollow;

  /// No description provided for @takeItOneStepAt.
  ///
  /// In pt_BR, this message translates to:
  /// **'Um passo de cada vez para reduzir ou deixar o vape, com apoio nos momentos de vontade.'**
  String get takeItOneStepAt;

  /// No description provided for @letSAdjustYourTracking.
  ///
  /// In pt_BR, this message translates to:
  /// **'Vamos ajustar o acompanhamento ao que você quer fazer agora.'**
  String get letSAdjustYourTracking;

  /// No description provided for @aPenguinOfYourOwn.
  ///
  /// In pt_BR, this message translates to:
  /// **'Um pinguim pra chamar de seu'**
  String get aPenguinOfYourOwn;

  /// No description provided for @tryAccessoriesOnYourJourney.
  ///
  /// In pt_BR, this message translates to:
  /// **'Experimente os acessórios do seu companheiro de jornada.'**
  String get tryAccessoriesOnYourJourney;

  /// No description provided for @argThisHelpsSetYour.
  ///
  /// In pt_BR, this message translates to:
  /// **'{arg1} Isso ajuda a definir seu ponto de partida.'**
  String argThisHelpsSetYour(Object arg1);

  /// No description provided for @whatMotivatesYouMost.
  ///
  /// In pt_BR, this message translates to:
  /// **'O que mais te motiva?'**
  String get whatMotivatesYouMost;

  /// No description provided for @chooseTheReasonYouWant.
  ///
  /// In pt_BR, this message translates to:
  /// **'Escolha o motivo que você quer levar para o seu plano.'**
  String get chooseTheReasonYouWant;

  /// No description provided for @havingMoreFreedom.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ter mais liberdade'**
  String get havingMoreFreedom;

  /// No description provided for @takingCareOfMyWell.
  ///
  /// In pt_BR, this message translates to:
  /// **'Cuidar do meu bem-estar'**
  String get takingCareOfMyWell;

  /// No description provided for @spendingLess.
  ///
  /// In pt_BR, this message translates to:
  /// **'Gastar menos'**
  String get spendingLess;

  /// No description provided for @beingThereForThePeople.
  ///
  /// In pt_BR, this message translates to:
  /// **'Estar presente para quem amo'**
  String get beingThereForThePeople;

  /// No description provided for @optionalYourAnswerStaysOn.
  ///
  /// In pt_BR, this message translates to:
  /// **'Resposta opcional, guardada neste aparelho até você concluir.'**
  String get optionalYourAnswerStaysOn;

  /// No description provided for @whatHelpsWhenACraving.
  ///
  /// In pt_BR, this message translates to:
  /// **'O que ajuda na hora da vontade?'**
  String get whatHelpsWhenACraving;

  /// No description provided for @tryBothOptionsAndLeave.
  ///
  /// In pt_BR, this message translates to:
  /// **'Experimente as duas opções e deixe aberta a que quer tentar primeiro.'**
  String get tryBothOptionsAndLeave;

  /// No description provided for @yourCurrentEstimatedSpendingOver.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu gasto atual estimado em 30 dias é de {arg1}.'**
  String yourCurrentEstimatedSpendingOver(Object arg1);

  /// No description provided for @yourPlanToCutDown.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu plano para reduzir'**
  String get yourPlanToCutDown;

  /// No description provided for @yourPlanToQuitVaping.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu plano para deixar o vape'**
  String get yourPlanToQuitVaping;

  /// No description provided for @argPuffsPerDay.
  ///
  /// In pt_BR, this message translates to:
  /// **'{arg1} puffs por dia'**
  String argPuffsPerDay(Object arg1);

  /// No description provided for @timerStartsToday.
  ///
  /// In pt_BR, this message translates to:
  /// **'Contador a partir de hoje'**
  String get timerStartsToday;

  /// No description provided for @logPuffsInTodayAnd.
  ///
  /// In pt_BR, this message translates to:
  /// **'Registre em Hoje e acompanhe o consumo em relação à sua meta.'**
  String get logPuffsInTodayAnd;

  /// No description provided for @trackYourVapeFreeTime.
  ///
  /// In pt_BR, this message translates to:
  /// **'Acompanhe seu tempo sem vape e seus registros na aba Progresso.'**
  String get trackYourVapeFreeTime;

  /// No description provided for @optionalCommunity.
  ///
  /// In pt_BR, this message translates to:
  /// **'Comunidade opcional'**
  String get optionalCommunity;

  /// No description provided for @xpRankingsForPeopleAged.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ranking de XP para maiores de 18 anos. Você escolhe participar e pode usar um nome neutro. Seus registros ficam privados.'**
  String get xpRankingsForPeopleAged;

  /// No description provided for @stepArgOfArg.
  ///
  /// In pt_BR, this message translates to:
  /// **'Etapa {arg1} de {arg2}'**
  String stepArgOfArg(Object arg1, Object arg2);

  /// No description provided for @couldNotSaveThisStep.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível guardar esta etapa no aparelho.'**
  String get couldNotSaveThisStep;

  /// No description provided for @checkPricesAndTermsBefore.
  ///
  /// In pt_BR, this message translates to:
  /// **'Confira os valores e as condições antes de decidir. Salvar o plano não gera cobrança.'**
  String get checkPricesAndTermsBefore;

  /// No description provided for @saveMyPlanAndSee.
  ///
  /// In pt_BR, this message translates to:
  /// **'Salvar meu plano e ver assinatura'**
  String get saveMyPlanAndSee;

  /// No description provided for @skipQuestion.
  ///
  /// In pt_BR, this message translates to:
  /// **'Pular pergunta'**
  String get skipQuestion;

  /// No description provided for @breathingForYourFirstBreak.
  ///
  /// In pt_BR, this message translates to:
  /// **'Respiração para a primeira pausa'**
  String get breathingForYourFirstBreak;

  /// No description provided for @pathsForYourFirstBreak.
  ///
  /// In pt_BR, this message translates to:
  /// **'Caminhos para a primeira pausa'**
  String get pathsForYourFirstBreak;

  /// No description provided for @openTheGuidedBreakIn.
  ///
  /// In pt_BR, this message translates to:
  /// **'Abra a pausa guiada em Hoje. Se preferir mudar de foco, os puzzles ficam no mesmo lugar.'**
  String get openTheGuidedBreakIn;

  /// No description provided for @openPathsInTodayYou.
  ///
  /// In pt_BR, this message translates to:
  /// **'Abra Caminhos em Hoje. Você pode jogar novos desafios quando quiser.'**
  String get openPathsInTodayYou;

  /// No description provided for @missionsThatEarnAccessories.
  ///
  /// In pt_BR, this message translates to:
  /// **'Missões que viram acessórios'**
  String get missionsThatEarnAccessories;

  /// No description provided for @earnCoinsFromPuzzlesAnd.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ganhe moedas com puzzles e pausas. Escolha novas peças para o seu pinguim.'**
  String get earnCoinsFromPuzzlesAnd;

  /// No description provided for @fullAccess.
  ///
  /// In pt_BR, this message translates to:
  /// **'Acesso completo'**
  String get fullAccess;

  /// No description provided for @planCurrentlyUnavailable.
  ///
  /// In pt_BR, this message translates to:
  /// **'Plano indisponível no momento'**
  String get planCurrentlyUnavailable;

  /// No description provided for @theStoreHasNotConfirmed.
  ///
  /// In pt_BR, this message translates to:
  /// **'A loja ainda não confirmou acesso ativo. Aguarde a confirmação ou tente restaurar suas compras.'**
  String get theStoreHasNotConfirmed;

  /// No description provided for @purchaseCanceledNothingChanged.
  ///
  /// In pt_BR, this message translates to:
  /// **'Compra cancelada. Nenhuma alteração foi feita.'**
  String get purchaseCanceledNothingChanged;

  /// No description provided for @couldNotCompleteThePurchase.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível concluir a compra. Tente novamente.'**
  String get couldNotCompleteThePurchase;

  /// No description provided for @startArg.
  ///
  /// In pt_BR, this message translates to:
  /// **'Começar {arg1}'**
  String startArg(Object arg1);

  /// No description provided for @subscribe.
  ///
  /// In pt_BR, this message translates to:
  /// **'Assinar'**
  String get subscribe;

  /// No description provided for @subscriptionsUnavailable.
  ///
  /// In pt_BR, this message translates to:
  /// **'Assinaturas indisponíveis'**
  String get subscriptionsUnavailable;

  /// No description provided for @yourSubscriptionRenewsAutomaticallyCancel.
  ///
  /// In pt_BR, this message translates to:
  /// **'A assinatura será renovada automaticamente. Cancele quando quiser nos ajustes da loja.'**
  String get yourSubscriptionRenewsAutomaticallyCancel;

  /// No description provided for @privacy.
  ///
  /// In pt_BR, this message translates to:
  /// **'Privacidade'**
  String get privacy;

  /// No description provided for @termsOfUse.
  ///
  /// In pt_BR, this message translates to:
  /// **'Termos de uso'**
  String get termsOfUse;

  /// No description provided for @couldNotLoadPlansTry.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível carregar os planos. Tentar novamente'**
  String get couldNotLoadPlansTry;

  /// No description provided for @settings.
  ///
  /// In pt_BR, this message translates to:
  /// **'Configurações'**
  String get settings;

  /// No description provided for @shopAndWardrobe.
  ///
  /// In pt_BR, this message translates to:
  /// **'Loja e guarda-roupa'**
  String get shopAndWardrobe;

  /// No description provided for @myJourney.
  ///
  /// In pt_BR, this message translates to:
  /// **'Minha jornada'**
  String get myJourney;

  /// No description provided for @monthlyRecaps.
  ///
  /// In pt_BR, this message translates to:
  /// **'Retrospectivas'**
  String get monthlyRecaps;

  /// No description provided for @yourMonthOneStepAt.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu mês, um passo de cada vez'**
  String get yourMonthOneStepAt;

  /// No description provided for @yourHabitsDays.
  ///
  /// In pt_BR, this message translates to:
  /// **'SEU RITMO · 7 DIAS'**
  String get yourHabitsDays;

  /// No description provided for @howWeCalculateYourHabits.
  ///
  /// In pt_BR, this message translates to:
  /// **'Como seu ritmo é calculado'**
  String get howWeCalculateYourHabits;

  /// No description provided for @aLookAtYourJourney.
  ///
  /// In pt_BR, this message translates to:
  /// **'Uma leitura da sua jornada'**
  String get aLookAtYourJourney;

  /// No description provided for @weUseTheLastFull.
  ///
  /// In pt_BR, this message translates to:
  /// **'Usamos os últimos 7 dias completos, sem incluir hoje. No modo reduzir, 70% considera o avanço da estimativa inicial até a meta do dia; 30%, os dias dentro da meta. No modo parar, 70% considera o tempo registrado sem vape; 30%, os dias completos da sequência.\n\nSão necessários 3 dias com dados. Dias desconhecidos não viram zero. As fases refletem o ritmo recente e podem mudar; não apagam conquistas. Não é uma avaliação de saúde.'**
  String get weUseTheLastFull;

  /// No description provided for @gotIt.
  ///
  /// In pt_BR, this message translates to:
  /// **'Entendi'**
  String get gotIt;

  /// No description provided for @eachDayHelpsRevealYour.
  ///
  /// In pt_BR, this message translates to:
  /// **'Cada dia ajuda a revelar seu ritmo.'**
  String get eachDayHelpsRevealYour;

  /// No description provided for @oneStepAtATime.
  ///
  /// In pt_BR, this message translates to:
  /// **'Um passo de cada vez. Continue no seu ritmo.'**
  String get oneStepAtATime;

  /// No description provided for @yourJourneyContinuesOneDay.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu caminho continua. Um dia de cada vez.'**
  String get yourJourneyContinuesOneDay;

  /// No description provided for @recentHabitsArg.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ritmo recente: {arg1}'**
  String recentHabitsArg(Object arg1);

  /// No description provided for @waitingForThreeFullDays.
  ///
  /// In pt_BR, this message translates to:
  /// **'Aguardando três dias completos com dados'**
  String get waitingForThreeFullDays;

  /// No description provided for @argOfDaysWithData.
  ///
  /// In pt_BR, this message translates to:
  /// **'{arg1} de 7 dias com dados{arg2}'**
  String argOfDaysWithData(Object arg1, Object arg2);

  /// No description provided for @argOfDaysToReveal.
  ///
  /// In pt_BR, this message translates to:
  /// **'{arg1} de 3 dias para revelar seu ritmo'**
  String argOfDaysToReveal(Object arg1);

  /// No description provided for @waitAMomentAndTry.
  ///
  /// In pt_BR, this message translates to:
  /// **'Aguarde um instante e tente novamente.'**
  String get waitAMomentAndTry;

  /// No description provided for @logged.
  ///
  /// In pt_BR, this message translates to:
  /// **'Registrado'**
  String get logged;

  /// No description provided for @couldNotLogThisEntry.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível registrar. Tente novamente.'**
  String get couldNotLogThisEntry;

  /// No description provided for @logPuff.
  ///
  /// In pt_BR, this message translates to:
  /// **'Registrar puff'**
  String get logPuff;

  /// No description provided for @logAPuffNow.
  ///
  /// In pt_BR, this message translates to:
  /// **'Registrar um puff agora?'**
  String get logAPuffNow;

  /// No description provided for @thisEntryWillBeAdded.
  ///
  /// In pt_BR, this message translates to:
  /// **'O registro entra na sua jornada de hoje.'**
  String get thisEntryWillBeAdded;

  /// No description provided for @yourMonthIsUnderway.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu mês está acontecendo'**
  String get yourMonthIsUnderway;

  /// No description provided for @yourFirstRecapAppearsAt.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sua primeira retrospectiva aparece quando um mês com registros terminar.'**
  String get yourFirstRecapAppearsAt;

  /// No description provided for @reviewMyMonth.
  ///
  /// In pt_BR, this message translates to:
  /// **'Rever meu mês'**
  String get reviewMyMonth;

  /// No description provided for @yourArgOnDesvape.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu {arg1} no DesVape'**
  String yourArgOnDesvape(Object arg1);

  /// No description provided for @oneStepAtATime375.
  ///
  /// In pt_BR, this message translates to:
  /// **'Um passo\nde cada vez'**
  String get oneStepAtATime375;

  /// No description provided for @aStoryToldThroughYour.
  ///
  /// In pt_BR, this message translates to:
  /// **'Uma história feita com seus registros.'**
  String get aStoryToldThroughYour;

  /// No description provided for @puffsLogged.
  ///
  /// In pt_BR, this message translates to:
  /// **'Puffs registrados'**
  String get puffsLogged;

  /// No description provided for @argArgDaysWithoutData.
  ///
  /// In pt_BR, this message translates to:
  /// **'{arg1} {arg2}. Dias sem dados não contam como zero.'**
  String argArgDaysWithoutData(Object arg1, Object arg2);

  /// No description provided for @loggedDailyAverage.
  ///
  /// In pt_BR, this message translates to:
  /// **'Média diária registrada'**
  String get loggedDailyAverage;

  /// No description provided for @comparedWithThePreviousMonth.
  ///
  /// In pt_BR, this message translates to:
  /// **'Em relação ao mês anterior, com todos os dias registrados nos dois meses.'**
  String get comparedWithThePreviousMonth;

  /// No description provided for @breaksYouConfirmed.
  ///
  /// In pt_BR, this message translates to:
  /// **'Pausas que você confirmou.'**
  String get breaksYouConfirmed;

  /// No description provided for @bestStreakThisMonth.
  ///
  /// In pt_BR, this message translates to:
  /// **'Melhor sequência no mês'**
  String get bestStreakThisMonth;

  /// No description provided for @timeWithinThisMonthAll.
  ///
  /// In pt_BR, this message translates to:
  /// **'Tempo dentro deste mês. Acumulado: {arg1}.'**
  String timeWithinThisMonthAll(Object arg1);

  /// No description provided for @consistencyThisMonth.
  ///
  /// In pt_BR, this message translates to:
  /// **'Consistência no mês'**
  String get consistencyThisMonth;

  /// No description provided for @yourLongestStreakOfLogged.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sua maior sequência de dias registrados dentro da meta.'**
  String get yourLongestStreakOfLogged;

  /// No description provided for @timeWithTheMostEntries.
  ///
  /// In pt_BR, this message translates to:
  /// **'Período com mais registros'**
  String get timeWithTheMostEntries;

  /// No description provided for @aTimeToNoticeWithout.
  ///
  /// In pt_BR, this message translates to:
  /// **'Um horário para observar com cuidado, sem cobrança.'**
  String get aTimeToNoticeWithout;

  /// No description provided for @argStartsHere.
  ///
  /// In pt_BR, this message translates to:
  /// **'{arg1} começa daqui.'**
  String argStartsHere(Object arg1);

  /// No description provided for @oneStepAtATime394.
  ///
  /// In pt_BR, this message translates to:
  /// **'Um passo\nde cada vez.'**
  String get oneStepAtATime394;

  /// No description provided for @whatYouWentThroughIs.
  ///
  /// In pt_BR, this message translates to:
  /// **'O que você viveu faz parte da sua jornada.'**
  String get whatYouWentThroughIs;

  /// No description provided for @shareMyMonth.
  ///
  /// In pt_BR, this message translates to:
  /// **'Compartilhar meu mês'**
  String get shareMyMonth;

  /// No description provided for @previewSocialSharingIsNot.
  ///
  /// In pt_BR, this message translates to:
  /// **'Prévia • envio para redes sociais ainda não disponível'**
  String get previewSocialSharingIsNot;

  /// No description provided for @myArg.
  ///
  /// In pt_BR, this message translates to:
  /// **'Meu {arg1}'**
  String myArg(Object arg1);

  /// No description provided for @argMyBestStreak.
  ///
  /// In pt_BR, this message translates to:
  /// **'{arg1}\nMinha melhor sequência'**
  String argMyBestStreak(Object arg1);

  /// No description provided for @argArgOfConsistency.
  ///
  /// In pt_BR, this message translates to:
  /// **'{arg1} {arg2} de consistência'**
  String argArgOfConsistency(Object arg1, Object arg2);

  /// No description provided for @oneStepAtATime401.
  ///
  /// In pt_BR, this message translates to:
  /// **'Um passo de cada vez.'**
  String get oneStepAtATime401;

  /// No description provided for @off.
  ///
  /// In pt_BR, this message translates to:
  /// **'Desligadas'**
  String get off;

  /// No description provided for @argPerDay.
  ///
  /// In pt_BR, this message translates to:
  /// **'{arg1} por dia'**
  String argPerDay(Object arg1);

  /// No description provided for @remindersAtAmPmAnd.
  ///
  /// In pt_BR, this message translates to:
  /// **'Lembretes às 9h, 15h e/ou 20h, conforme a frequência. Sem cobrança.'**
  String get remindersAtAmPmAnd;

  /// No description provided for @notificationsWereNotAuthorizedYou.
  ///
  /// In pt_BR, this message translates to:
  /// **'As notificações não foram autorizadas. Você pode permitir nos Ajustes do sistema.'**
  String get notificationsWereNotAuthorizedYou;

  /// No description provided for @openSettingsDesvapeNotifications.
  ///
  /// In pt_BR, this message translates to:
  /// **'Abra Ajustes → DesVape → Notificações.'**
  String get openSettingsDesvapeNotifications;

  /// No description provided for @openSettings.
  ///
  /// In pt_BR, this message translates to:
  /// **'Abrir Ajustes'**
  String get openSettings;

  /// No description provided for @account.
  ///
  /// In pt_BR, this message translates to:
  /// **'Conta'**
  String get account;

  /// No description provided for @signInMethodArg.
  ///
  /// In pt_BR, this message translates to:
  /// **'Acesso: {arg1}'**
  String signInMethodArg(Object arg1);

  /// No description provided for @changePassword.
  ///
  /// In pt_BR, this message translates to:
  /// **'Alterar senha'**
  String get changePassword;

  /// No description provided for @weSentYouALink.
  ///
  /// In pt_BR, this message translates to:
  /// **'Enviamos um link para definir uma nova senha.'**
  String get weSentYouALink;

  /// No description provided for @couldNotSend.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível enviar'**
  String get couldNotSend;

  /// No description provided for @notifications.
  ///
  /// In pt_BR, this message translates to:
  /// **'Notificações'**
  String get notifications;

  /// No description provided for @mascotAndExperience.
  ///
  /// In pt_BR, this message translates to:
  /// **'Mascote e experiência'**
  String get mascotAndExperience;

  /// No description provided for @subscription.
  ///
  /// In pt_BR, this message translates to:
  /// **'Assinatura'**
  String get subscription;

  /// No description provided for @desvapeAccessActive.
  ///
  /// In pt_BR, this message translates to:
  /// **'DesVape • acesso ativo'**
  String get desvapeAccessActive;

  /// No description provided for @subscriptionNotYetVerified.
  ///
  /// In pt_BR, this message translates to:
  /// **'Assinatura ainda não verificada'**
  String get subscriptionNotYetVerified;

  /// No description provided for @seePlans.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ver planos'**
  String get seePlans;

  /// No description provided for @yourSubscriptionIsActive.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sua assinatura está ativa.'**
  String get yourSubscriptionIsActive;

  /// No description provided for @noActiveSubscriptionWasFound.
  ///
  /// In pt_BR, this message translates to:
  /// **'Nenhuma assinatura ativa foi encontrada para esta conta.'**
  String get noActiveSubscriptionWasFound;

  /// No description provided for @couldNotVerifyYourPurchases.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não foi possível verificar suas compras. Confira sua conexão e tente novamente. Nenhuma compra foi alterada.'**
  String get couldNotVerifyYourPurchases;

  /// No description provided for @manageSubscriptionInTheStore.
  ///
  /// In pt_BR, this message translates to:
  /// **'Gerenciar assinatura na loja'**
  String get manageSubscriptionInTheStore;

  /// No description provided for @privacyAndData.
  ///
  /// In pt_BR, this message translates to:
  /// **'Privacidade e dados'**
  String get privacyAndData;

  /// No description provided for @whereIsMyDataStored.
  ///
  /// In pt_BR, this message translates to:
  /// **'Onde meus dados ficam?'**
  String get whereIsMyDataStored;

  /// No description provided for @yourData.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seus dados'**
  String get yourData;

  /// No description provided for @yourJourneyIsKeptSeparate.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sua jornada fica separada por conta. Se ativar a sincronização, metas, gastos estimados, consumo e horários, abstinência, atividades, resultados, aparência, avatar e som são guardados no Supabase. Motivos, gatilhos e intensidades ficam neste aparelho. O Supabase gerencia e-mail, sessão, nome e foto privada.'**
  String get yourJourneyIsKeptSeparate;

  /// No description provided for @privacyPolicy.
  ///
  /// In pt_BR, this message translates to:
  /// **'Política de privacidade'**
  String get privacyPolicy;

  /// No description provided for @exportData.
  ///
  /// In pt_BR, this message translates to:
  /// **'Exportar dados'**
  String get exportData;

  /// No description provided for @comingInAFutureUpdate.
  ///
  /// In pt_BR, this message translates to:
  /// **'Disponível em uma próxima etapa'**
  String get comingInAFutureUpdate;

  /// No description provided for @about.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sobre'**
  String get about;

  /// No description provided for @support.
  ///
  /// In pt_BR, this message translates to:
  /// **'Suporte'**
  String get support;

  /// No description provided for @language.
  ///
  /// In pt_BR, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @alcohol.
  ///
  /// In pt_BR, this message translates to:
  /// **'Álcool'**
  String get alcohol;

  /// No description provided for @coinCount.
  ///
  /// In pt_BR, this message translates to:
  /// **'{count, plural, =1{1 moeda} other{{count} moedas}}'**
  String coinCount(int count);

  /// No description provided for @participantCount.
  ///
  /// In pt_BR, this message translates to:
  /// **'{count, plural, =1{1 participante} other{{count} participantes}}'**
  String participantCount(int count);

  /// No description provided for @penguinAlias.
  ///
  /// In pt_BR, this message translates to:
  /// **'Pinguim {code}'**
  String penguinAlias(String code);

  /// No description provided for @progressFirstSteps.
  ///
  /// In pt_BR, this message translates to:
  /// **'Primeiros passos'**
  String get progressFirstSteps;

  /// No description provided for @progressFindingPace.
  ///
  /// In pt_BR, this message translates to:
  /// **'Encontrando ritmo'**
  String get progressFindingPace;

  /// No description provided for @progressConsistency.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ganhando constância'**
  String get progressConsistency;

  /// No description provided for @progressSteady.
  ///
  /// In pt_BR, this message translates to:
  /// **'Ritmo firme'**
  String get progressSteady;

  /// No description provided for @progressGettingStarted.
  ///
  /// In pt_BR, this message translates to:
  /// **'Sua jornada está começando'**
  String get progressGettingStarted;

  /// No description provided for @progressNextStage.
  ///
  /// In pt_BR, this message translates to:
  /// **' · Próximo: {stage}'**
  String progressNextStage(String stage);

  /// No description provided for @billingMonth.
  ///
  /// In pt_BR, this message translates to:
  /// **'mês'**
  String get billingMonth;

  /// No description provided for @billingThreeMonths.
  ///
  /// In pt_BR, this message translates to:
  /// **'3 meses'**
  String get billingThreeMonths;

  /// No description provided for @freeWeeks.
  ///
  /// In pt_BR, this message translates to:
  /// **'{count, plural, =1{1 semana grátis} other{{count} semanas grátis}}'**
  String freeWeeks(int count);

  /// No description provided for @freeMonths.
  ///
  /// In pt_BR, this message translates to:
  /// **'{count, plural, =1{1 mês grátis} other{{count} meses grátis}}'**
  String freeMonths(int count);

  /// No description provided for @freeYears.
  ///
  /// In pt_BR, this message translates to:
  /// **'{count, plural, =1{1 ano grátis} other{{count} anos grátis}}'**
  String freeYears(int count);

  /// No description provided for @recapDayCount.
  ///
  /// In pt_BR, this message translates to:
  /// **'{count, plural, =1{1 dia com registro} other{{count} dias com registro}}'**
  String recapDayCount(int count);

  /// No description provided for @recapConsistency.
  ///
  /// In pt_BR, this message translates to:
  /// **'{count, plural, =1{1 dia de consistência} other{{count} dias de consistência}}'**
  String recapConsistency(int count);

  /// No description provided for @reminderChannel.
  ///
  /// In pt_BR, this message translates to:
  /// **'Lembretes de pausa'**
  String get reminderChannel;

  /// No description provided for @reminderMorning1.
  ///
  /// In pt_BR, this message translates to:
  /// **'Um novo dia, no seu ritmo. Qual será sua primeira pausa?'**
  String get reminderMorning1;

  /// No description provided for @reminderMorning2.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu motivo continua com você. Reserve um instante para lembrá-lo.'**
  String get reminderMorning2;

  /// No description provided for @reminderMorning3.
  ///
  /// In pt_BR, this message translates to:
  /// **'Que tal começar com uma pausa antes do próximo puff?'**
  String get reminderMorning3;

  /// No description provided for @reminderMorning4.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não precisa resolver o dia inteiro. Cuide do próximo passo.'**
  String get reminderMorning4;

  /// No description provided for @reminderMorning5.
  ///
  /// In pt_BR, this message translates to:
  /// **'Deixe uma atividade à mão para quando a vontade aparecer.'**
  String get reminderMorning5;

  /// No description provided for @reminderAfternoon1.
  ///
  /// In pt_BR, this message translates to:
  /// **'Uma pausa cabe no meio do dia. Quer respirar por um minuto?'**
  String get reminderAfternoon1;

  /// No description provided for @reminderAfternoon2.
  ///
  /// In pt_BR, this message translates to:
  /// **'Se a vontade chegou, uma atividade curta pode ocupar sua atenção.'**
  String get reminderAfternoon2;

  /// No description provided for @reminderAfternoon3.
  ///
  /// In pt_BR, this message translates to:
  /// **'Como está sua tarde? Registre seu ritmo, sem cobrança.'**
  String get reminderAfternoon3;

  /// No description provided for @reminderAfternoon4.
  ///
  /// In pt_BR, this message translates to:
  /// **'Seu próximo passo pode ser pequeno. Escolha o que ajuda agora.'**
  String get reminderAfternoon4;

  /// No description provided for @reminderAfternoon5.
  ///
  /// In pt_BR, this message translates to:
  /// **'Quer mudar o foco? Há uma partida curta esperando por você.'**
  String get reminderAfternoon5;

  /// No description provided for @reminderEvening1.
  ///
  /// In pt_BR, this message translates to:
  /// **'Antes de encerrar o dia, reconheça uma pausa que fez diferença.'**
  String get reminderEvening1;

  /// No description provided for @reminderEvening2.
  ///
  /// In pt_BR, this message translates to:
  /// **'Se hoje foi difícil, seu caminho continua. Um passo de cada vez.'**
  String get reminderEvening2;

  /// No description provided for @reminderEvening3.
  ///
  /// In pt_BR, this message translates to:
  /// **'A vontade apareceu? Você pode abrir seus motivos e fazer uma pausa.'**
  String get reminderEvening3;

  /// No description provided for @reminderEvening4.
  ///
  /// In pt_BR, this message translates to:
  /// **'Reserve um momento tranquilo para olhar seu progresso de hoje.'**
  String get reminderEvening4;

  /// No description provided for @reminderEvening5.
  ///
  /// In pt_BR, this message translates to:
  /// **'Não precisa fazer tudo agora. Escolha uma pequena pausa para esta noite.'**
  String get reminderEvening5;

  /// No description provided for @accessoryPinkBeanie.
  ///
  /// In pt_BR, this message translates to:
  /// **'Gorro rosa'**
  String get accessoryPinkBeanie;

  /// No description provided for @accessorySunglasses.
  ///
  /// In pt_BR, this message translates to:
  /// **'Óculos escuros'**
  String get accessorySunglasses;

  /// No description provided for @accessoryScarf.
  ///
  /// In pt_BR, this message translates to:
  /// **'Cachecol'**
  String get accessoryScarf;

  /// No description provided for @accessoryLilacBeanie.
  ///
  /// In pt_BR, this message translates to:
  /// **'Gorro lilás'**
  String get accessoryLilacBeanie;

  /// No description provided for @accessoryBlueCap.
  ///
  /// In pt_BR, this message translates to:
  /// **'Boné azul'**
  String get accessoryBlueCap;

  /// No description provided for @accessoryDuckHat.
  ///
  /// In pt_BR, this message translates to:
  /// **'Chapéu de patinho'**
  String get accessoryDuckHat;

  /// No description provided for @accessoryPinkBow.
  ///
  /// In pt_BR, this message translates to:
  /// **'Laço rosa'**
  String get accessoryPinkBow;

  /// No description provided for @accessoryGoldCrown.
  ///
  /// In pt_BR, this message translates to:
  /// **'Coroa dourada'**
  String get accessoryGoldCrown;

  /// No description provided for @accessoryHeartGlasses.
  ///
  /// In pt_BR, this message translates to:
  /// **'Óculos de coração'**
  String get accessoryHeartGlasses;

  /// No description provided for @accessoryRoundGlasses.
  ///
  /// In pt_BR, this message translates to:
  /// **'Óculos redondos'**
  String get accessoryRoundGlasses;

  /// No description provided for @accessoryPinkScarf.
  ///
  /// In pt_BR, this message translates to:
  /// **'Cachecol rosa'**
  String get accessoryPinkScarf;

  /// No description provided for @accessoryLilacScarf.
  ///
  /// In pt_BR, this message translates to:
  /// **'Cachecol lilás'**
  String get accessoryLilacScarf;

  /// No description provided for @accessoryBowTie.
  ///
  /// In pt_BR, this message translates to:
  /// **'Gravata borboleta'**
  String get accessoryBowTie;

  /// No description provided for @accessoryHeartNecklace.
  ///
  /// In pt_BR, this message translates to:
  /// **'Colar de coração'**
  String get accessoryHeartNecklace;

  /// No description provided for @accessoryRainbowScarf.
  ///
  /// In pt_BR, this message translates to:
  /// **'Cachecol arco-íris'**
  String get accessoryRainbowScarf;

  /// No description provided for @accessoryMirroredGlasses.
  ///
  /// In pt_BR, this message translates to:
  /// **'Óculos esportivos espelhados estilo Juliet'**
  String get accessoryMirroredGlasses;

  /// No description provided for @accessorySportGlasses.
  ///
  /// In pt_BR, this message translates to:
  /// **'Óculos esportivos'**
  String get accessorySportGlasses;

  /// No description provided for @accessoryGoldChain.
  ///
  /// In pt_BR, this message translates to:
  /// **'Corrente dourada'**
  String get accessoryGoldChain;

  /// No description provided for @accessorySilverChain.
  ///
  /// In pt_BR, this message translates to:
  /// **'Corrente prateada'**
  String get accessorySilverChain;

  /// No description provided for @accessoryBlackFlatCap.
  ///
  /// In pt_BR, this message translates to:
  /// **'Boné preto de aba reta'**
  String get accessoryBlackFlatCap;

  /// No description provided for @accessoryRedBackwardCap.
  ///
  /// In pt_BR, this message translates to:
  /// **'Boné vermelho para trás'**
  String get accessoryRedBackwardCap;

  /// No description provided for @accessoryBrazilBucketHat.
  ///
  /// In pt_BR, this message translates to:
  /// **'Chapéu bucket verde e amarelo'**
  String get accessoryBrazilBucketHat;

  /// No description provided for @accessoryBlackBeanie.
  ///
  /// In pt_BR, this message translates to:
  /// **'Gorro preto'**
  String get accessoryBlackBeanie;

  /// No description provided for @accessoryDarkPlaidScarf.
  ///
  /// In pt_BR, this message translates to:
  /// **'Cachecol xadrez escuro'**
  String get accessoryDarkPlaidScarf;

  /// No description provided for @accessorySantaHat.
  ///
  /// In pt_BR, this message translates to:
  /// **'Gorro de Papai Noel'**
  String get accessorySantaHat;

  /// No description provided for @accessoryReindeerAntlers.
  ///
  /// In pt_BR, this message translates to:
  /// **'Chifres de rena'**
  String get accessoryReindeerAntlers;

  /// No description provided for @accessoryCowboyHat.
  ///
  /// In pt_BR, this message translates to:
  /// **'Chapéu de cowboy'**
  String get accessoryCowboyHat;

  /// No description provided for @accessoryGamerHeadset.
  ///
  /// In pt_BR, this message translates to:
  /// **'Fone gamer'**
  String get accessoryGamerHeadset;

  /// No description provided for @accessoryFuturisticVisor.
  ///
  /// In pt_BR, this message translates to:
  /// **'Visor futurista'**
  String get accessoryFuturisticVisor;

  /// No description provided for @accessoryWizardHat.
  ///
  /// In pt_BR, this message translates to:
  /// **'Chapéu de mago'**
  String get accessoryWizardHat;

  /// No description provided for @accessoryIcedChain.
  ///
  /// In pt_BR, this message translates to:
  /// **'Corrente cravejada'**
  String get accessoryIcedChain;

  /// No description provided for @accessorySpaceHelmet.
  ///
  /// In pt_BR, this message translates to:
  /// **'Capacete espacial'**
  String get accessorySpaceHelmet;

  /// No description provided for @accessorySantaBeard.
  ///
  /// In pt_BR, this message translates to:
  /// **'Barba de Papai Noel'**
  String get accessorySantaBeard;

  /// No description provided for @recapRecordedSummary.
  ///
  /// In pt_BR, this message translates to:
  /// **'{count, plural, =1{1 dia com registro} other{{count} dias com registro}}. Dias sem dados não contam como zero.'**
  String recapRecordedSummary(int count);

  /// No description provided for @missionProgress.
  ///
  /// In pt_BR, this message translates to:
  /// **'{steps} de {target}'**
  String missionProgress(int steps, int target);

  /// No description provided for @recapLower.
  ///
  /// In pt_BR, this message translates to:
  /// **'menor'**
  String get recapLower;

  /// No description provided for @recapHigher.
  ///
  /// In pt_BR, this message translates to:
  /// **'maior'**
  String get recapHigher;

  /// No description provided for @authenticatedAccount.
  ///
  /// In pt_BR, this message translates to:
  /// **'conta autenticada'**
  String get authenticatedAccount;

  /// No description provided for @addedCoins.
  ///
  /// In pt_BR, this message translates to:
  /// **'+{count, plural, =1{1 moeda} other{{count} moedas}}'**
  String addedCoins(int count);

  /// No description provided for @previewPuffCount.
  ///
  /// In pt_BR, this message translates to:
  /// **'{count, plural, =1{1 puff} other{{count} puffs}}'**
  String previewPuffCount(int count);

  /// No description provided for @signInSeparator.
  ///
  /// In pt_BR, this message translates to:
  /// **'ou'**
  String get signInSeparator;

  /// No description provided for @communityRank.
  ///
  /// In pt_BR, this message translates to:
  /// **'{position}º'**
  String communityRank(int position);

  /// No description provided for @communityXp.
  ///
  /// In pt_BR, this message translates to:
  /// **'{xp} XP'**
  String communityXp(int xp);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt': {
  switch (locale.countryCode) {
    case 'BR': return AppLocalizationsPtBr();
   }
  break;
   }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'pt': return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
