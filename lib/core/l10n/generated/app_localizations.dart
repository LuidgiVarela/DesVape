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
  /// **'Fase {current} de {total}'**
  String activityPhase(int current, int total);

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
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['pt'].contains(locale.languageCode);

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
    case 'pt': return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
