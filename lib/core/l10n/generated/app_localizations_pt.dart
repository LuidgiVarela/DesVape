// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get reasonsPrivate => 'Só seus. Guardados neste aparelho.';

  @override
  String get reasonsEmpty => 'O que faz essa jornada valer a pena para você?';

  @override
  String get reasonLabel => 'Meu motivo';

  @override
  String get removeReason => 'Remover motivo';

  @override
  String get addReason => 'Adicionar motivo';

  @override
  String get saveReasons => 'Guardar meus motivos';

  @override
  String get editReasons => 'Editar meus motivos';

  @override
  String get rememberYourReasons => 'Lembre por que você começou';

  @override
  String get mascotSoundLabel => 'Som do pinguim';

  @override
  String get mascotSoundHint => 'Um piu discreto ao tocar.';

  @override
  String get recentPuffsLess => 'Nos últimos 3 dias completos, menos puffs que nos 3 anteriores.';

  @override
  String get recentPuffsMore => 'Nos últimos 3 dias completos, mais puffs que nos 3 anteriores. Um dia de cada vez.';

  @override
  String get recentPuffsSteady => 'Seu total de puffs se manteve estável nos últimos dois períodos de 3 dias.';

  @override
  String get puffTimingTitle => 'Quando você mais vapeia';

  @override
  String get puffTimingEmpty => 'Continue registrando para descobrir seus horários de maior uso.';

  @override
  String get puffTimingScope => 'Registros com horário · todo o histórico';

  @override
  String get puffTimingBalanced => 'Sem predomínio';

  @override
  String get puffTimingBalancedBody => 'Não há um período de maior uso definido.';

  @override
  String get puffTimingOvernight => 'Madrugada';

  @override
  String get puffTimingMorning => 'Manhã';

  @override
  String get puffTimingAfternoon => 'Tarde';

  @override
  String get puffTimingEvening => 'Noite';

  @override
  String get puffTimingOvernightBody => 'A madrugada é o seu período de maior uso.';

  @override
  String get puffTimingMorningBody => 'A manhã é o seu período de maior uso.';

  @override
  String get puffTimingAfternoonBody => 'A tarde é o seu período de maior uso.';

  @override
  String get puffTimingEveningBody => 'A noite é o seu período de maior uso.';

  @override
  String get authConfigMissing => 'Este build está sem a configuração da conta. Inicie o app com config/local.json.';

  @override
  String get authStorageUnavailable => 'Não foi possível acessar a sessão segura. No iOS Simulator, reinstale o build assinado com Keychain habilitado e reabra o app. Seus dados não foram apagados.';

  @override
  String get authStartupFailed => 'Não foi possível iniciar o serviço de conta. Feche e reabra o app. Se continuar, confira a configuração do build.';

  @override
  String get authCompleteFields => 'Preencha os campos válidos abaixo para continuar.';

  @override
  String get authEmailTitle => 'Confira seu e-mail';

  @override
  String get authSignupSent => 'Enviamos as instruções de confirmação para:';

  @override
  String get authSignupInstructions => 'Abra o link no mesmo aparelho em que iniciou o cadastro. Confira também o spam. Se este e-mail já tiver conta, tente entrar ou recuperar a senha.';

  @override
  String get authRecoverySent => 'Se houver uma conta com este e-mail, enviaremos um link para redefinir a senha. Confira também o spam.';

  @override
  String get authBackToForm => 'Usar outro e-mail';

  @override
  String get authNetworkError => 'Não foi possível conectar. Confira sua internet e tente novamente.';

  @override
  String get authInvalidCredentials => 'E-mail ou senha incorretos. Confira e tente novamente.';

  @override
  String get authUnconfirmed => 'Confirme seu e-mail antes de entrar. Procure a mensagem de confirmação na caixa de entrada ou no spam.';

  @override
  String get authRateLimit => 'Muitas tentativas em pouco tempo. Aguarde alguns minutos antes de tentar novamente.';

  @override
  String get authPasswordRejected => 'A senha não atende aos requisitos ou é igual à anterior. Escolha outra senha mais forte.';

  @override
  String get authSignupUnavailable => 'O cadastro por e-mail está indisponível no momento. Tente novamente mais tarde.';

  @override
  String get authEmailRejected => 'Este e-mail não pode receber o cadastro. Confira o endereço ou tente outro e-mail.';

  @override
  String get authExistingAccount => 'Já existe uma conta com este e-mail. Entre ou recupere sua senha.';

  @override
  String get authExpiredLink => 'Este link expirou ou não pôde ser validado. Solicite outro e abra no mesmo aparelho.';

  @override
  String get authPasswordRequired => 'Informe sua senha.';

  @override
  String get progressRecentSummary => 'Sua evolução, dia após dia.';

  @override
  String get chartNoDataHint => 'Os dias sem registro ficam vazios.';

  @override
  String get appName => 'DesVape';

  @override
  String get signIn => 'Entrar';

  @override
  String get signUp => 'Criar conta';

  @override
  String get recoverAccount => 'Recuperar senha';

  @override
  String get newPassword => 'Nova senha';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Senha';

  @override
  String get confirmPassword => 'Confirmar senha';

  @override
  String get authHeadline => 'Seu próximo passo\ncomeça aqui.';

  @override
  String get authSubtitle => 'Uma conta sua. Uma jornada no seu ritmo.';

  @override
  String get emailInvalid => 'Informe um e-mail válido.';

  @override
  String get passwordInvalid => 'Use de 8 a 128 caracteres.';

  @override
  String get passwordMismatch => 'As senhas precisam ser iguais.';

  @override
  String get authError => 'Não foi possível concluir. Confira os dados e sua conexão.';

  @override
  String get credentialsError => 'Confira e-mail e senha. Se necessário, confirme seu e-mail.';

  @override
  String get authEmailSent => 'Confira seu e-mail para continuar. Se houver uma conta elegível, você receberá as instruções.';

  @override
  String get sendRecovery => 'Enviar instruções';

  @override
  String get savePassword => 'Salvar nova senha';

  @override
  String get forgotPassword => 'Esqueci minha senha';

  @override
  String get authSetup => 'A conexão com a conta está indisponível. Confira a configuração do app e reinicie.';

  @override
  String get guestAccess => 'Continuar sem conta · desenvolvimento';

  @override
  String get signOut => 'Sair da conta';

  @override
  String get guestAccount => 'Modo local de desenvolvimento';

  @override
  String get accountEmailHint => 'A sincronização da jornada é opcional e pode ser ativada nas Configurações.';

  @override
  String get profilePending => 'Alterações locais aguardando sincronização.';

  @override
  String get syncProfile => 'Sincronizar perfil';

  @override
  String get profileSyncError => 'Não foi possível sincronizar agora. Seus dados locais foram mantidos.';

  @override
  String get changePhoto => 'Alterar foto';

  @override
  String get photoConfirm => 'Usar esta foto';

  @override
  String get photoPreview => 'Sua foto';

  @override
  String get photoError => 'Não foi possível usar a foto. Confira a permissão da galeria e sua conexão.';

  @override
  String get photoHint => 'A foto será salva em sua conta. O enquadramento circular usa o centro da imagem.';

  @override
  String get accountSection => 'Sua conta';

  @override
  String get freePlanLabel => 'Plano Free';

  @override
  String get photoSignIn => 'Entre em uma conta para adicionar sua foto.';

  @override
  String get blockTitle => 'Um espaço para cada peça.';

  @override
  String get blockHint => 'Encaixe todas as peças nos espaços.';

  @override
  String get blockRound => 'Rodada';

  @override
  String get blockPlaced => 'Peça encaixada';

  @override
  String get blockRetry => 'Jogar outro puzzle';

  @override
  String get blockNoFit => 'Essa peça não cabe aqui. Tente outro espaço.';

  @override
  String get blockEnd => 'A vontade passou?';

  @override
  String get blockOption => 'Puzzle de encaixe';

  @override
  String get blockOptionHint => 'Uma forma de cada vez · 30–60 segundos';

  @override
  String get blockNext => 'Próxima rodada';

  @override
  String get blockDone => 'Tudo se encaixou.';

  @override
  String get plusPill => 'Plus ✦';

  @override
  String get premiumUnavailable => 'O Plus ainda não está disponível para compra. Explore a prévia sem cobrança.';

  @override
  String get mascotAlt => 'Companheiro DesVape';

  @override
  String get logoutHint => 'Os registros ficam neste aparelho e reaparecem ao entrar nesta mesma conta.';

  @override
  String get profileNameOnly => 'Nome';

  @override
  String get profileSynced => 'Perfil sincronizado';

  @override
  String get plusHome => 'Conhecer DesVape Plus';

  @override
  String get plusHomeHint => 'Uma prévia do próximo passo';

  @override
  String get personalSection => 'Seu perfil';

  @override
  String get editPersonal => 'Editar perfil';

  @override
  String get nameLabel => 'Como podemos chamar você?';

  @override
  String get nameHint => 'Seu nome ou apelido';

  @override
  String get personalHint => 'Só neste aparelho. Você pode deixar o nome em branco.';

  @override
  String get avatarLabel => 'Escolha seu símbolo';

  @override
  String get avatarWind => 'Vento';

  @override
  String get avatarHorizon => 'Horizonte';

  @override
  String get avatarSpark => 'Centelha';

  @override
  String get avatarTide => 'Maré';

  @override
  String get savePersonal => 'Salvar perfil';

  @override
  String get invalidName => 'Use até 40 caracteres, sem quebras de linha.';

  @override
  String get appearanceSystem => 'Automático';

  @override
  String get appearanceLight => 'Claro';

  @override
  String get appearanceDark => 'Escuro';

  @override
  String get saveAppearance => 'Usar esta aparência';

  @override
  String get personalFallback => 'Seu espaço';

  @override
  String get personalSaved => 'Perfil atualizado';

  @override
  String get fittingOption => 'Encaixar as peças';

  @override
  String get fittingHint => 'Um pequeno mosaico · até 2 minutos';

  @override
  String get fittingTitle => 'Cada peça, no seu lugar.';

  @override
  String get fittingInstruction => 'Escolha uma peça e toque no espaço com a mesma forma. Ou arraste para encaixar.';

  @override
  String get fittingFinished => 'Tudo se encaixou. Como você está?';

  @override
  String get fittingTimeUp => 'Pode deixar assim. Como você está?';

  @override
  String get fittingPiece => 'Peça';

  @override
  String get fittingSlot => 'Espaço';

  @override
  String get fittingPlaced => 'Encaixado';

  @override
  String get fittingSelected => 'Selecionada';

  @override
  String get fittingNext => 'Próximo mosaico';

  @override
  String get fittingStage => 'Mosaico';

  @override
  String get plusBenefitTitle => 'Mais apoio para o seu caminho.';

  @override
  String get plusBenefitBody => 'Novas formas de pausar, entender seu ritmo e seguir com intenção.';

  @override
  String get plusPreviewNote => 'Em planejamento · nada será cobrado';

  @override
  String get plusFreeNote => 'Nome, avatar, temas e ferramentas atuais continuam gratuitos.';

  @override
  String get plansTitle => 'Planos';

  @override
  String get plansPreview => 'Prévia · sem cobrança';

  @override
  String get plansHeading => 'Mais possibilidades.\nNo seu tempo.';

  @override
  String get plansNotice => 'Todos os recursos atuais continuam disponíveis. O Premium ainda está em planejamento.';

  @override
  String get freePlan => 'Gratuito';

  @override
  String get availableNow => 'Disponível hoje';

  @override
  String get premiumPlan => 'DesVape Plus';

  @override
  String get plannedLabel => 'Planejado';

  @override
  String get premiumNotice => 'Recursos propostos, ainda não disponíveis. Preços e condições serão definidos antes do lançamento.';

  @override
  String get freeTracking => 'Registro de puffs e desfazer';

  @override
  String get freeTimer => 'Tempo sem vape e retomadas';

  @override
  String get freeProgress => 'Gráficos, histórico e conquistas atuais';

  @override
  String get freeCraving => 'Respiração, memória e encaixe';

  @override
  String get premiumHistory => 'Análises e filtros de histórico';

  @override
  String get premiumAchievements => 'Conquistas avançadas';

  @override
  String get premiumPersonalization => 'Temas exclusivos e novas distrações';

  @override
  String get premiumGuidance => 'Plano guiado';

  @override
  String get keepFree => 'Continuar com o gratuito';

  @override
  String get viewPlans => 'Conhecer os planos';

  @override
  String get appearanceLabel => 'Aparência';

  @override
  String get systemAppearance => 'Automática · acompanha o sistema';

  @override
  String get chartDetails => 'Como ler os gráficos';

  @override
  String get chartReduceShort => 'Puffs por dia · traço = meta';

  @override
  String get chartQuitShort => 'Puffs por dia · hoje parcial';

  @override
  String get mapShort => '28 dias · toque para ver';

  @override
  String get chartEmptyKey => 'Vazio: sem informação · verde forte: zero';

  @override
  String get chartTimeEmptyKey => 'Vazio: sem intervalo registrado';

  @override
  String get previousSession => 'Sequência anterior';

  @override
  String get olderSession => 'Sequência encerrada';

  @override
  String get showAchievements => 'Ver conquistas';

  @override
  String get focusTitle => 'Seu passo agora';

  @override
  String get focusScheduled => 'Seu começo está marcado. Conheça uma pausa que combine com você.';

  @override
  String get focusFirstHour => 'Uma hora de cada vez. Você pode começar por uma pausa.';

  @override
  String get focusPause => 'Se a vontade vier, escolha uma pausa.';

  @override
  String get focusObserve => 'Observe seu ritmo. Registre sem se julgar.';

  @override
  String get focusContinue => 'Hoje foi difícil. O próximo passo ainda é seu.';

  @override
  String get openSupport => 'Encontrar uma pausa';

  @override
  String get journeyNarrativeTitle => 'Seu caminho está aqui.';

  @override
  String get journeyNarrativeEmpty => 'O primeiro passo já aconteceu: você escolheu começar.';

  @override
  String journeyNarrative(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você atravessou $countString vontades. Cada pausa faz parte da sua história.',
      one: 'Você atravessou uma vontade. Esse passo faz parte da sua história.',
    );
    return '$_temp0';
  }

  @override
  String get journeyHistoryNote => 'Recomeçar não apaga o que veio antes.';

  @override
  String get showOlderSessions => 'Ver sequências anteriores';

  @override
  String get showFewerSessions => 'Mostrar menos';

  @override
  String get recentChartCaption => 'Uma semana do seu caminho';

  @override
  String get supportHeading => 'Vamos passar por isso juntos.';

  @override
  String get supportSubtitle => 'Escolha algo para ocupar os próximos minutos.';

  @override
  String get breathingOption => 'Respirar por 60 segundos';

  @override
  String get breathingHint => 'Um ritmo tranquilo, sem pressa.';

  @override
  String get puzzleOption => 'Distrair a mente';

  @override
  String get puzzleHint => 'Encontre os pares · até 2 minutos.';

  @override
  String get waitOption => 'Esperar 5 minutos';

  @override
  String get waitHint => 'Você não precisa resolver tudo agora.';

  @override
  String get memoryTitle => 'Um par de cada vez.';

  @override
  String get memoryInstruction => 'Toque em duas peças e encontre os 8 pares.';

  @override
  String get memoryFinished => 'Pares encontrados. Como você está?';

  @override
  String get memoryTimeUp => 'Por hoje, está bom. Como você está?';

  @override
  String get urgePassed => 'A vontade passou?';

  @override
  String get chooseAnother => 'Ainda não. Escolher outra atividade';

  @override
  String get backToSupport => 'Voltar às opções';

  @override
  String memoryHidden(int position) {
    final intl.NumberFormat positionNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String positionString = positionNumberFormat.format(position);

    return 'Peça $positionString, virada';
  }

  @override
  String memoryVisible(int position, int symbol) {
    final intl.NumberFormat positionNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String positionString = positionNumberFormat.format(position);
    final intl.NumberFormat symbolNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String symbolString = symbolNumberFormat.format(symbol);

    return 'Peça $positionString, símbolo $symbolString';
  }

  @override
  String memoryMatched(int symbol) {
    final intl.NumberFormat symbolNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String symbolString = symbolNumberFormat.format(symbol);

    return 'Par encontrado, símbolo $symbolString';
  }

  @override
  String shortDays(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString dias',
      one: '1 dia',
      zero: '0 dias',
    );
    return '$_temp0';
  }

  @override
  String milestoneRemaining(String time) {
    return 'Faltam $time nesta sequência';
  }

  @override
  String get totalCravingsLabel => 'Vontades superadas';

  @override
  String get shortBestLabel => 'Melhor sequência';

  @override
  String get shortTotalLabel => 'Tempo acumulado';

  @override
  String get lessIntensity => '0 puffs';

  @override
  String get moreIntensity => 'Mais puffs';

  @override
  String get historyMap => 'Seu ritmo, dia a dia';

  @override
  String get historyMapHint => 'Últimos 28 dias · toque em um dia para ver o detalhe.';

  @override
  String get puffChartHint => 'Puffs registrados · a marca indica a meta de cada dia. Hoje é parcial.';

  @override
  String get quitChartHint => 'Puffs registrados por dia. Zero registrado é positivo; ausência de registro não confirma zero. Hoje é parcial.';

  @override
  String get heatmapPuffLegend => 'Menos puffs = verde mais forte. Zero registrado recebe o maior destaque.';

  @override
  String get heatmapQuitLegend => 'Menos puffs = verde mais forte. Zero registrado recebe o maior destaque.';

  @override
  String hoursRecorded(String hours) {
    return '$hours h de registro';
  }

  @override
  String get yourNumbers => 'Seu ponto de partida';

  @override
  String get preferencesSection => 'Preferências';

  @override
  String get aboutSection => 'Sobre o DesVape';

  @override
  String get localProfileLabel => 'Sua jornada';

  @override
  String get currentGoalLabel => 'Seu objetivo';

  @override
  String get recentEvolution => 'Evolução recente';

  @override
  String get tagline => 'Um passo de cada vez, no seu ritmo.';

  @override
  String get todayTab => 'Hoje';

  @override
  String get progressTab => 'Progresso';

  @override
  String get profileTab => 'Perfil';

  @override
  String get communityTab => 'Comunidade';

  @override
  String get todayTitle => 'Seu espaço para recomeçar';

  @override
  String get todaySubtitle => 'Pequenos passos também contam. Este espaço está sendo preparado para você.';

  @override
  String get previewLabel => 'Prévia · em construção';

  @override
  String get progressTitle => 'Progresso';

  @override
  String get progressDescription => 'Seu caminho poderá ser acompanhado por aqui.';

  @override
  String get goalTitle => 'Meta de hoje';

  @override
  String get goalDescription => 'Um espaço para metas que respeitem seu ritmo.';

  @override
  String get timeTitle => 'Tempo sem vape';

  @override
  String get timeDescription => 'Seu tempo será mostrado aqui quando você começar.';

  @override
  String get cravingTitle => 'Estou com vontade agora';

  @override
  String get cravingDescription => 'Em breve, pequenas atividades para fazer uma pausa.';

  @override
  String get progressPageTitle => 'Cada passo tem seu valor';

  @override
  String get progressPageDescription => 'Seu histórico e suas conquistas terão espaço aqui. Ainda não há registros nesta versão.';

  @override
  String get profilePageTitle => 'Do seu jeito';

  @override
  String get profilePageDescription => 'Suas preferências ficarão aqui. Esta versão funciona offline e não precisa de conta.';

  @override
  String get adultNotice => 'Para pessoas com 18 anos ou mais.';

  @override
  String get productNotice => 'O DesVape não oferece diagnóstico nem tratamento médico.';

  @override
  String get notFoundTitle => 'Página não encontrada';

  @override
  String get backToToday => 'Ir para Hoje';

  @override
  String get loadRetry => 'Não foi possível abrir seus dados. Tentar novamente';

  @override
  String get saveError => 'Não foi possível salvar. Seus registros anteriores continuam aqui. Tente novamente.';

  @override
  String get saving => 'Salvando…';

  @override
  String get welcomeTitle => 'Seu ritmo. Seu progresso.';

  @override
  String get welcomeBody => 'Reduza ou pare de vapear acompanhando seu progresso de forma simples.';

  @override
  String get startButton => 'Começar';

  @override
  String get continueButton => 'Continuar';

  @override
  String get backButton => 'Voltar';

  @override
  String get goalQuestion => 'Qual é seu objetivo agora?';

  @override
  String get quitGoal => 'Quero parar';

  @override
  String get reduceGoal => 'Quero reduzir';

  @override
  String get quitExplanation => 'Acompanhe seu tempo sem vape e suas conquistas.';

  @override
  String get reduceExplanation => 'Defina metas menores e reduza aos poucos.';

  @override
  String get consumptionQuestion => 'Como é seu uso hoje?';

  @override
  String get estimateHint => 'Uma estimativa já é suficiente.';

  @override
  String get puffsPerDay => 'Puffs aproximados por dia';

  @override
  String get spendPerPurchase => 'Gasto aproximado por compra ou troca';

  @override
  String get purchaseFrequency => 'Frequência de compra ou troca';

  @override
  String get weekly => 'A cada 7 dias';

  @override
  String get fortnightly => 'A cada 14 dias';

  @override
  String get monthly => 'A cada 30 dias';

  @override
  String get invalidPuffs => 'Informe um número inteiro entre 1 e 100.000.';

  @override
  String get invalidSpend => 'Informe um valor de 0 a 1.000.000,00, sem separador de milhar.';

  @override
  String get startQuestion => 'Quando você quer começar?';

  @override
  String get targetQuestion => 'Qual meta inicial parece realista?';

  @override
  String get startNow => 'Agora';

  @override
  String get startNowHint => 'O contador começa ao concluir este resumo.';

  @override
  String get chooseDate => 'Escolher uma data';

  @override
  String get futureDateHint => 'Escolha um dia futuro para começar.';

  @override
  String get targetHint => 'Sugerimos cerca de 20% a menos. Ajuste para o que parece possível para você.';

  @override
  String get dailyTarget => 'Meta máxima de puffs por dia';

  @override
  String get invalidTarget => 'Escolha uma meta entre 1 e seu consumo inicial.';

  @override
  String get summaryTitle => 'Seu ponto de partida';

  @override
  String get startJourney => 'Começar minha jornada';

  @override
  String summaryPuffs(int value) {
    final intl.NumberFormat valueNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$valueString puffs/dia',
      one: '1 puff/dia',
    );
    return 'Consumo inicial: $_temp0';
  }

  @override
  String summaryTarget(int value) {
    final intl.NumberFormat valueNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$valueString puffs/dia',
      one: '1 puff/dia',
      zero: '0 puffs/dia',
    );
    return 'Meta inicial: $_temp0';
  }

  @override
  String summarySpend(String amount, String period) {
    return 'Gasto estimado: $amount · $period';
  }

  @override
  String summaryDate(String date) {
    return 'Início: $date';
  }

  @override
  String onboardingStep(int step) {
    final intl.NumberFormat stepNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String stepString = stepNumberFormat.format(step);

    return 'Etapa $stepString de 4';
  }

  @override
  String get todayHeading => 'Hoje, no seu ritmo';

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
      other: '$countString puffs restantes para sua meta de hoje.',
      one: '1 puff restante para sua meta de hoje.',
      zero: '0 puffs restantes para sua meta de hoje.',
    );
    return '$_temp0';
  }

  @override
  String get overTarget => 'Hoje passou da meta. Amanhã você continua.';

  @override
  String baselineComparison(String percent) {
    return 'O registro de hoje equivale a $percent% do consumo inicial estimado.';
  }

  @override
  String get recordPuff => '+ Registrar puff';

  @override
  String undoPuff(String date) {
    return 'Desfazer último registro ($date)';
  }

  @override
  String get confirmDay => 'Confirmar registros de hoje';

  @override
  String get confirmedDay => 'Registros de hoje confirmados. Você ainda pode adicionar puffs.';

  @override
  String get zeroHint => 'Nenhum puff registrado ainda. Confirme seus registros para distinguir zero consumo de um dia sem informação.';

  @override
  String get provisionalHint => 'Hoje é parcial. A meta é contabilizada ao fim do dia.';

  @override
  String cravingsToday(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString vontades atravessadas hoje',
      one: '1 vontade atravessada hoje',
      zero: '0 vontades atravessadas hoje',
    );
    return '$_temp0';
  }

  @override
  String get personalProgress => 'Seu progresso pessoal';

  @override
  String withinDays(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString dias dentro da meta',
      one: '1 dia dentro da meta',
      zero: '0 dias dentro da meta',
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
      other: '$countString dias',
      one: '1 dia',
      zero: '0 dias',
    );
    return 'Melhor sequência: $_temp0';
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
      other: '$daysString dias',
      one: '1 dia',
      zero: '0 dias',
    );
    String _temp1 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hoursString horas',
      one: '1 hora',
      zero: '0 horas',
    );
    String _temp2 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutesString minutos',
      one: '1 minuto',
      zero: '0 minutos',
    );
    return '$_temp0, $_temp1 e $_temp2';
  }

  @override
  String get timeWithoutVape => 'Tempo sem vape';

  @override
  String startDateLabel(String date) {
    return 'Início: $date';
  }

  @override
  String scheduledStart(String date) {
    return 'Seu início está marcado para $date.';
  }

  @override
  String get estimatedAvoided => 'Valor estimado não gasto';

  @override
  String get moneyExplanation => 'Estimativa pelo gasto médio informado e pelos períodos sem uso registrados. Não representa economia comprovada.';

  @override
  String nextQuitMilestone(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$daysString dias',
      one: '1 dia',
    );
    return 'Próxima conquista: $_temp0';
  }

  @override
  String get allMilestones => 'Você alcançou os marcos iniciais. Continue no seu ritmo.';

  @override
  String get relapseTitle => 'Registrar uso de vape?';

  @override
  String get relapseBody => 'Isso não apaga o progresso que você já fez. Vamos registrar 1 puff e começar uma nova sequência agora, mantendo a anterior.';

  @override
  String get relapseConfirm => 'Registrar e recomeçar';

  @override
  String get cancelButton => 'Cancelar';

  @override
  String get beforeStartUse => 'O uso será registrado sem alterar sua data de início.';

  @override
  String get lastSevenDays => 'Últimos 7 dias';

  @override
  String get noRecord => 'Sem informação';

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
    return '$_temp0 · meta $targetString';
  }

  @override
  String get dayInProgress => 'Em andamento';

  @override
  String get withinTarget => 'Dentro da meta';

  @override
  String get aboveTarget => 'Acima da meta';

  @override
  String get noCompletedDays => 'A evolução aparecerá após o primeiro dia encerrado com registros.';

  @override
  String evolutionLess(String percent) {
    return 'Média registrada: $percent% abaixo da estimativa inicial.';
  }

  @override
  String evolutionMore(String percent) {
    return 'Média registrada: $percent% acima da estimativa inicial.';
  }

  @override
  String get historyHint => 'Dias sem informação não contam como dias sem consumo. Uma pausa não apaga suas conquistas.';

  @override
  String get totalQuitTime => 'Tempo acumulado sem vape';

  @override
  String get longestQuitTime => 'Maior sequência';

  @override
  String journeyStart(String date) {
    return 'Início da jornada: $date';
  }

  @override
  String get sessionHistory => 'Histórico de sequências';

  @override
  String get activeSession => 'Sequência atual';

  @override
  String sessionPeriod(String start, String end) {
    return '$start até $end';
  }

  @override
  String get achievementsTitle => 'Conquistas pessoais';

  @override
  String get noAchievements => 'Suas conquistas aparecerão aqui, um passo de cada vez.';

  @override
  String get firstRecordAward => 'Primeiro registro';

  @override
  String get firstDayAward => 'Primeiro dia dentro da meta';

  @override
  String get threeDaysAward => '3 dias de consistência';

  @override
  String get sevenDaysAward => '7 dias de consistência';

  @override
  String get firstCravingAward => 'Primeira vontade atravessada';

  @override
  String get tenCravingsAward => '10 vontades atravessadas';

  @override
  String quitDaysAward(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$daysString dias sem vape',
      one: '1 dia sem vape',
    );
    return '$_temp0';
  }

  @override
  String get cravingHeading => 'Segura só um pouco.';

  @override
  String get cravingBody => 'Segura só mais um pouco. Siga seu ritmo.';

  @override
  String get breatheIn => 'Inspire suavemente';

  @override
  String get breatheOut => 'Solte o ar devagar';

  @override
  String get breatheOwnPace => 'Respire como for confortável. Ou só acompanhe o tempo.';

  @override
  String secondsRemaining(int seconds) {
    final intl.NumberFormat secondsNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$secondsString segundos',
      one: '1 segundo',
      zero: '0 segundos',
    );
    return '$_temp0';
  }

  @override
  String get cravingReady => 'A pausa terminou. Como foi para você?';

  @override
  String get cravingDone => 'Consegui passar por essa vontade';

  @override
  String get cravingFeedback => 'Você deu espaço a essa pausa. Um passo de cada vez.';

  @override
  String get leavePause => 'Voltar sem registrar';

  @override
  String get profileLocal => 'Escolha nas Configurações se quer sincronizar sua jornada entre aparelhos.';

  @override
  String get notificationsNotEnabled => 'Notificações não ativadas. Nenhuma permissão foi solicitada.';

  @override
  String profileGoal(String goal) {
    return 'Objetivo: $goal';
  }

  @override
  String dailyAverageSpend(String amount) {
    return 'Gasto médio estimado: $amount/dia';
  }

  @override
  String get optionalSpend => 'Gasto e frequência · opcional';

  @override
  String get paywallTitle => 'Continue sua jornada';

  @override
  String get paywallSubtitle => 'Tenha o DesVape ao seu lado enquanto você reduz ou deixa o vape.';

  @override
  String get paywallProgress => 'Acompanhe seu progresso';

  @override
  String get paywallCraving => 'Supere momentos de vontade';

  @override
  String get paywallGoals => 'Metas e conquistas';

  @override
  String get paywallHistory => 'Veja sua evolução ao longo do tempo';

  @override
  String trialPreview(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$daysString dias grátis',
      one: '1 dia grátis',
    );
    return '$_temp0';
  }

  @override
  String get monthlyPlan => 'Mensal';

  @override
  String get fullExperience => 'A experiência completa';

  @override
  String get pricePending => 'Preço ainda não definido';

  @override
  String get billingPreviewNotice => 'Prévia de assinatura. Nenhuma compra ou trial será iniciado nesta versão.';

  @override
  String get billingTermsPreview => 'Após o período grátis, a assinatura será renovada automaticamente. Cancele quando quiser.';

  @override
  String get trialUnavailable => 'Trial disponível em breve';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get restoreUnavailable => 'A restauração estará disponível quando as compras forem integradas.';

  @override
  String get restoreNoAccess => 'Nenhuma assinatura ativa foi encontrada.';

  @override
  String get developmentContinue => 'Testar o app · modo desenvolvimento';

  @override
  String get developmentAccessHint => 'Acesso temporário para testar. Não é trial nem assinatura.';

  @override
  String get backToApp => 'Voltar ao app';

  @override
  String get accountPreferences => 'Conta e preferências';

  @override
  String get subscriptionInactive => 'Assinatura não ativada';

  @override
  String get subscriptionTrial => 'Trial ativo';

  @override
  String get subscriptionActive => 'Assinatura ativa';

  @override
  String get subscriptionExpired => 'Assinatura expirada';

  @override
  String get subscriptionPreview => 'Acesso de desenvolvimento';

  @override
  String get subscriptionLoadFailed => 'Não foi possível verificar seu acesso. Tente novamente.';

  @override
  String get subscriptionRetry => 'Verificar acesso';

  @override
  String get paywallStartingPoint => 'Seu ponto de partida';

  @override
  String get blockTapHint => 'Toque na peça e depois no espaço. Toque na peça encaixada para retirá-la.';

  @override
  String get blockOccupied => 'Ocupado';

  @override
  String get blockEmpty => 'Livre';

  @override
  String get urgeYes => 'Sim, passou';

  @override
  String get urgeNotYet => 'Ainda não';

  @override
  String get myReasons => 'Meus motivos';

  @override
  String get rememberReasons => 'O que fez você começar? Reserve um momento para lembrar por que essa mudança importa para você.';

  @override
  String trialFullAccess(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$daysString dias grátis para usar o DesVape completo.',
      one: '1 dia grátis para usar o DesVape completo.',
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
      other: 'Começar $daysString dias grátis',
      one: 'Começar 1 dia grátis',
    );
    return '$_temp0';
  }

  @override
  String get bestChoice => 'Melhor escolha';

  @override
  String get billingPreviewBadge => 'Prévia · sem cobrança';

  @override
  String get quarterlyPlan => 'Trimestral';

  @override
  String get blockRemove => 'Retirar peça';

  @override
  String get blockOutside => 'Fora da forma';

  @override
  String get activityHubTitle => 'Ocupar minha cabeça';

  @override
  String get activityHubSubtitle => 'Atividades rápidas para mudar o foco por alguns minutos.';

  @override
  String get activityShortSession => 'Uma partida curta';

  @override
  String get activityDuration => 'Aproximadamente 2–4 minutos';

  @override
  String get activityContinue => 'Continuar jogando';

  @override
  String get pathsTitle => 'Caminhos';

  @override
  String get pathsDescription => 'Gire as peças e ligue a entrada à saída.';

  @override
  String get shapesTitle => 'Formas';

  @override
  String get shapesDescription => 'Encaixe todas as peças na silhueta.';

  @override
  String get gardenTitle => 'Jardim de Pares';

  @override
  String get gardenDescription => 'Encontre os pares e exercite a memória.';

  @override
  String get detailsTitle => 'Detalhes';

  @override
  String get detailsDescription => 'Encontre objetos escondidos na cena.';

  @override
  String get activityUndo => 'Desfazer';

  @override
  String get activityReset => 'Recomeçar';

  @override
  String get activityHint => 'Dica';

  @override
  String get activitySkip => 'Pular fase';

  @override
  String get activityEntry => 'Entrada';

  @override
  String get activityExit => 'Saída';

  @override
  String activityPhase(int current) {
    final intl.NumberFormat currentNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);

    return 'Fase $currentString';
  }

  @override
  String pathCell(int row, int column) {
    final intl.NumberFormat rowNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String rowString = rowNumberFormat.format(row);
    final intl.NumberFormat columnNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String columnString = columnNumberFormat.format(column);

    return 'Peça na linha $rowString, coluna $columnString. Toque para girar.';
  }

  @override
  String gardenPairs(int found, int total) {
    final intl.NumberFormat foundNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String foundString = foundNumberFormat.format(found);
    final intl.NumberFormat totalNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$foundString de $totalString pares encontrados';
  }

  @override
  String get activityRetry => 'Tentar novamente';

  @override
  String get activitySaveError => 'Não foi possível salvar agora. Seu progresso nesta tela foi mantido.';

  @override
  String get activityAssetError => 'Não foi possível abrir a cena.';

  @override
  String get activityLevels => 'Fases';

  @override
  String get activitySkipped => 'Outro desafio, no seu ritmo.';

  @override
  String get activityComplete => 'Fase concluída';

  @override
  String get activityNext => 'Próxima fase';

  @override
  String get activityFinishSession => 'Encerrar por aqui';

  @override
  String get activityCheckIn => 'Como está a vontade agora?';

  @override
  String get activityPassed => 'Passou';

  @override
  String get activityReduced => 'Diminuiu';

  @override
  String get activityStrong => 'Ainda está forte';

  @override
  String get activityOneMore => 'Continuar por mais uma fase';

  @override
  String get activityOtherGame => 'Outro jogo';

  @override
  String get detailsSceneLabel => 'Cena ilustrada para explorar. Amplie para procurar os objetos.';

  @override
  String get detailsZoom => 'Amplie com dois dedos e explore a cena.';

  @override
  String get objectKey => 'Chave';

  @override
  String get objectBlueCup => 'Xícara azul';

  @override
  String get objectScissors => 'Tesoura';

  @override
  String get objectWateringCan => 'Regador';

  @override
  String get objectButterfly => 'Borboleta';

  @override
  String get objectApple => 'Maçã';

  @override
  String get objectBird => 'Pássaro';

  @override
  String get objectBook => 'Livro';

  @override
  String get objectOchreBook => 'Livro amarelo fechado';

  @override
  String get objectWhiteCup => 'Xícara branca';

  @override
  String get objectShell => 'Concha';

  @override
  String get couldNotOpenThePage => 'Não foi possível abrir a página. Verifique sua conexão e tente novamente.';

  @override
  String get finishSigningInInYour => 'Conclua o acesso no navegador. Se fechou ou cancelou, volte às opções abaixo.';

  @override
  String get youCanceledSignInYou => 'Você cancelou o acesso. Pode tentar novamente quando quiser.';

  @override
  String get couldNotOpenTheBrowser => 'Não foi possível abrir o navegador. Tente novamente ou use e-mail.';

  @override
  String get thisSignInMethodIs => 'Este método ainda não está configurado nesta versão. Continue com e-mail.';

  @override
  String get couldNotStartSignIn => 'Não foi possível iniciar o acesso. Tente novamente ou use e-mail.';

  @override
  String get couldNotVerifyTheSign => 'Não foi possível validar o retorno do login. Tente entrar novamente.';

  @override
  String get backToSignInOptions => 'Voltar às opções de acesso';

  @override
  String get continueWithEmail => 'Continuar com e-mail';

  @override
  String get alreadyHaveAnAccountSign => 'Já tem uma conta? Entrar';

  @override
  String get continueWithoutAnAccountDevelopment => 'Continuar sem conta • desenvolvimento';

  @override
  String get cancelPasswordRecovery => 'Cancelar recuperação';

  @override
  String get deleteAccount => 'Excluir conta';

  @override
  String get yourAccountProfilePhotoAnd => 'Sua conta, perfil, foto e jornada sincronizada serão excluídos. A jornada, motivos e registros desta conta neste aparelho serão apagados. Isso não pode ser desfeito. Dados locais em outros aparelhos precisam ser apagados lá.';

  @override
  String get deletingYourAccountDoesNot => 'Excluir a conta não cancela uma assinatura da loja. Cancele-a nos ajustes de assinaturas antes de continuar.';

  @override
  String get iUnderstandAndWantTo => 'Entendo e quero excluir permanentemente';

  @override
  String get deleting => 'Excluindo…';

  @override
  String get finishCleanupOnThisDevice => 'Concluir limpeza neste aparelho';

  @override
  String get deletePermanently => 'Excluir permanentemente';

  @override
  String get yourAccountWasDeletedFrom => 'Sua conta foi excluída no servidor, mas falta concluir a limpeza deste aparelho ou encerrar a sessão. Toque em concluir para tentar novamente.';

  @override
  String get deletingAnAppleLinkedAccount => 'A exclusão de contas Apple ainda depende da revogação da autorização no servidor. Nada foi excluído por esta solicitação.';

  @override
  String get deletionDidNotFinishYour => 'A exclusão não foi concluída. Sua foto pode já ter sido removida, mas a conta e os registros locais foram preservados. Tente novamente.';

  @override
  String get couldNotConfirmDeletionWith => 'Não foi possível confirmar a exclusão com esta sessão. Seus dados locais não foram apagados. Entre novamente ou procure o suporte.';

  @override
  String get couldNotConfirmDeletionYour => 'Não foi possível confirmar a exclusão. Seus dados locais foram preservados. Verifique sua conexão e tente novamente.';

  @override
  String get continueWithApple => 'Continuar com Apple';

  @override
  String get continueWithGoogle => 'Continuar com Google';

  @override
  String get togetherAtOurOwnPace => 'Juntos, cada um no seu ritmo.';

  @override
  String get beTheFirstToJoin => 'Seja a primeira pessoa a participar.';

  @override
  String get confirmYourParticipation => 'Confirme sua participação';

  @override
  String get joinIfYouWant => 'Participe se quiser';

  @override
  String get yourProfileWillReappearAfter => 'Seu perfil volta a aparecer após o aceite. Sua identificação e foto compartilhada serão mantidas.';

  @override
  String get otherParticipantsWillSeeYour => 'Outros participantes verão seu pinguim, posição, XP semanal e geral e a identificação que você escolher.';

  @override
  String get eachCoinEarnedFromActivities => 'Cada moeda ganha em atividades vale 1 XP. Compras não reduzem o XP. Consumo, abstinência e outros registros da jornada ficam privados.';

  @override
  String get useMyDisplayName => 'Usar meu nome de exibição';

  @override
  String get whenThisIsOffYou => 'Se desativado, você aparece como Pinguim e um código. Alterações no seu nome passam pelo filtro antes de aparecer.';

  @override
  String get showMyPhoto => 'Mostrar minha foto';

  @override
  String get sendsACopyOfThis => 'Envia uma cópia desta foto para revisão. Se aprovada, fica visível até você sair.';

  @override
  String get yourAvatarWillBeThe => 'Seu avatar será o pinguim.';

  @override
  String get iAmOrOlder => 'Tenho 18 anos ou mais.';

  @override
  String get iAgreeToShareThis => 'Concordo em compartilhar esses dados com a comunidade.';

  @override
  String communityRulesVersionArg(Object arg1) {
    return 'Regras da comunidade · versão $arg1';
  }

  @override
  String get onlyUseANameAnd => 'Use apenas nome e foto que você tenha direito de compartilhar. Respeite as outras pessoas. Não publique conteúdo ofensivo, discriminatório, sexual, violento ou ilegal, não divulgue dados de terceiros, não se passe por outra pessoa e não manipule o ranking. Fotos passam por revisão. Você pode denunciar ou bloquear perfis. A moderação pode remover fotos ou suspender a participação.';

  @override
  String get iHaveReadAndAccept => 'Li e aceito as regras da comunidade.';

  @override
  String get confirming => 'Confirmando…';

  @override
  String get confirmParticipation => 'Confirmar participação';

  @override
  String get joinTheCommunity => 'Participar da comunidade';

  @override
  String get leaveTheCommunity => 'Sair da comunidade';

  @override
  String get youCanLeaveAtAny => 'Você pode sair a qualquer momento. Seu perfil deixará de aparecer e suas moedas serão preservadas.';

  @override
  String get signInToJoinThe => 'Entre na sua conta para participar da comunidade.';

  @override
  String get yourSessionHasExpiredSign => 'Sua sessão expirou. Entre novamente.';

  @override
  String get tooManyAttemptsWaitA => 'Muitas tentativas. Aguarde um pouco e tente novamente.';

  @override
  String get thisProfileIsNoLonger => 'Este perfil não está mais disponível.';

  @override
  String get participationSuspended => 'Participação suspensa.';

  @override
  String get acceptTheRulesToJoin => 'Aceite as regras para participar da comunidade.';

  @override
  String get updateTheAppToRead => 'Atualize o aplicativo para ler e aceitar as regras atuais.';

  @override
  String get yourDisplayNameCannotBe => 'O nome do seu perfil não está disponível para uso na comunidade. Escolha a identificação gerada ou ajuste o nome no Perfil.';

  @override
  String get theCommunityIsCurrentlyUnavailable => 'A comunidade está indisponível no momento.';

  @override
  String get leaveTheCommunity75 => 'Sair da comunidade?';

  @override
  String get yourProfileWillBeRemoved => 'Seu perfil sai do ranking e a foto compartilhada é apagada. Suas moedas e seu XP continuam com você.';

  @override
  String get leave => 'Sair';

  @override
  String couldNotConfirmThatYou(Object arg1) {
    return 'Saída não confirmada. $arg1';
  }

  @override
  String get yourParticipationWasSuspendedBy => 'Participação suspensa pela moderação.';

  @override
  String get youAreNotAMember => 'Você não participa da comunidade.';

  @override
  String get weekly82 => 'Semanal';

  @override
  String get allTime => 'Geral';

  @override
  String get rankings => 'Ranking';

  @override
  String get youGotHereFirstNew => 'Você chegou primeiro. Novos participantes aparecerão aqui.';

  @override
  String get showMore => 'Ver mais';

  @override
  String get yourRank => 'Sua posição';

  @override
  String get resetsOnMondayAtUtc => 'Reinicia na segunda-feira, às 00h UTC.';

  @override
  String get allXpEarnedSoFar => 'Todo o XP acumulado. Compras não descontam XP.';

  @override
  String get blockParticipant => 'Bloquear participante?';

  @override
  String get neitherOfYouWillSee => 'Vocês deixarão de ver os perfis um do outro e de aparecer nos respectivos rankings.';

  @override
  String get block => 'Bloquear';

  @override
  String get participantBlocked => 'Participante bloqueado.';

  @override
  String get reportSentForReview => 'Denúncia enviada para análise.';

  @override
  String get backToTheCommunity => 'Voltar à comunidade';

  @override
  String get publicProfile => 'Perfil público';

  @override
  String get reportParticipant => 'Denunciar participante';

  @override
  String get impersonation => 'Identidade falsa';

  @override
  String get inappropriateName => 'Nome inadequado';

  @override
  String get inappropriatePhoto => 'Foto inadequada';

  @override
  String get possiblyUnderage => 'Possível menor de idade';

  @override
  String get spamOrAbuse => 'Spam ou abuso';

  @override
  String get report => 'Denunciar';

  @override
  String get participantSPhoto => 'Foto do participante';

  @override
  String get communityMember => 'Membro da comunidade';

  @override
  String get penguinCompanion => 'Pinguim companheiro';

  @override
  String get loadingProfile => 'Carregando perfil';

  @override
  String get weeklyXp => 'XP semanal';

  @override
  String get totalXp => 'XP total';

  @override
  String get thisWeek => 'Na semana';

  @override
  String get allTime112 => 'No geral';

  @override
  String get equippedItem => 'Peça equipada';

  @override
  String get equippedItems => 'Peças equipadas';

  @override
  String get yourBreaksAndTriggers => 'Suas pausas e gatilhos';

  @override
  String get yourTriggersLastDays => 'Seus gatilhos • últimos 7 dias';

  @override
  String outOfArgEntriesWith(Object arg1) {
    return 'Dos $arg1 registros com gatilho informado.';
  }

  @override
  String argWasYourMostFrequent(Object arg1) {
    return '$arg1 foi seu gatilho mais frequente nos últimos 7 dias.';
  }

  @override
  String yourCravingEasedInArg(Object arg1, Object arg2) {
    return 'Em $arg1 das últimas $arg2 pausas, a vontade diminuiu.';
  }

  @override
  String get breaksWithBeforeAndAfter => 'Pausas com respostas antes e depois, nos últimos 30 dias.';

  @override
  String get mild => 'Leve';

  @override
  String get moderate => 'Média';

  @override
  String get strong => 'Forte';

  @override
  String get boredom => 'Tédio';

  @override
  String get anxiety => 'Ansiedade';

  @override
  String get stress => 'Estresse';

  @override
  String get afterEating => 'Depois de comer';

  @override
  String get withFriends => 'Com amigos';

  @override
  String get workOrStudy => 'Trabalho/estudo';

  @override
  String get habit => 'Hábito automático';

  @override
  String get other => 'Outro';

  @override
  String get skip => 'Pular';

  @override
  String get yourPuffWasLoggedCould => 'O puff foi salvo. Não foi possível guardar o gatilho.';

  @override
  String get yourPuffIsSavedTry => 'O puff está salvo. Tente o gatilho novamente ou pule.';

  @override
  String get whatTriggeredItThisTime => 'O que mais pesou agora?';

  @override
  String get yourCravingEased => 'Sua vontade diminuiu.';

  @override
  String get couldNotSaveTryAgain => 'Não foi possível salvar. Tente novamente.';

  @override
  String get howDoYouFeelNow => 'E agora?';

  @override
  String get breakComplete => 'Pausa concluída';

  @override
  String get trySavingTheBreakAgain => 'Tentar salvar pausa novamente';

  @override
  String balanceArgCoinsPlusArg(Object arg1, Object arg2) {
    return 'Saldo de $arg1 moedas. Mais $arg2 moedas.';
  }

  @override
  String balanceArgCoins(Object arg1) {
    return 'Saldo de $arg1 moedas';
  }

  @override
  String get customizeYourPenguin => 'Personalizar pinguim';

  @override
  String get dailyMissions => 'Missões diárias';

  @override
  String get loadingMissions => 'Carregando missões';

  @override
  String get refreshMissions => 'Atualizar missões';

  @override
  String get solveAPuzzle => 'Resolver um puzzle';

  @override
  String get completeABreak => 'Completar uma pausa';

  @override
  String get doBothActivities => 'Fazer as duas atividades';

  @override
  String get showingTheLastConfirmedProgress => 'Exibindo o último progresso confirmado.';

  @override
  String get complete => 'Concluída';

  @override
  String get myPenguin => 'Meu pinguim';

  @override
  String get signInToOpenThe => 'Entre na sua conta para acessar a loja e o guarda-roupa.';

  @override
  String get head => 'Cabeça';

  @override
  String get face => 'Rosto';

  @override
  String get neck => 'Pescoço';

  @override
  String get beard => 'Barba';

  @override
  String buyArg(Object arg1) {
    return 'Comprar $arg1?';
  }

  @override
  String thisCostsArgCoinsThe(Object arg1) {
    return 'Serão usadas $arg1 moedas. A peça ficará no seu guarda-roupa.';
  }

  @override
  String get confirmPurchase => 'Confirmar compra';

  @override
  String get itemAddedToYourWardrobe => 'Peça adicionada ao guarda-roupa.';

  @override
  String get couldNotFinishRefreshBefore => 'Não foi possível concluir. Atualize antes de tentar de novo.';

  @override
  String get itemRemoved => 'Peça removida.';

  @override
  String get itemEquipped => 'Peça equipada.';

  @override
  String get shop => 'Loja';

  @override
  String get wardrobe => 'Guarda-roupa';

  @override
  String get refreshingAccessories => 'Atualizando acessórios';

  @override
  String get sessionUnavailableCheckThatYou => 'Sessão indisponível. Confira se sua conta está conectada.';

  @override
  String get connectionUnavailableRefreshToBuy => 'Conexão indisponível. Atualize para comprar ou equipar.';

  @override
  String get couldNotRefreshYourItems => 'Não foi possível atualizar suas peças.';

  @override
  String get theShopHasNoAccessories => 'A loja ainda está sem acessórios.';

  @override
  String get yourWardrobeIsEmptyTry => 'Seu guarda-roupa está vazio. Experimente uma peça na loja.';

  @override
  String get youDoNotHaveEnough => 'Saldo insuficiente para esta peça.';

  @override
  String get thePriceChangedCheckThe => 'O preço mudou. Confira o valor atualizado.';

  @override
  String get thisItemIsNoLonger => 'Esta peça saiu da loja.';

  @override
  String get thisItemIsAlreadyIn => 'Esta peça já está no seu guarda-roupa.';

  @override
  String get yourPenguinIsAlreadyWearing => 'Seu pinguim já está com essa combinação.';

  @override
  String get yourSessionChangedCheckYour => 'Sua sessão mudou. Confira sua conta.';

  @override
  String get noConnectionToConfirmRefresh => 'Sem conexão para confirmar. Atualize para verificar.';

  @override
  String get couldNotFinishRefreshAnd => 'Não foi possível concluir. Atualize e tente novamente.';

  @override
  String get balanceUnavailable => 'Saldo indisponível';

  @override
  String get tapAnItemToTry => 'Toque em uma peça para experimentar';

  @override
  String get equipped => 'Equipado';

  @override
  String get updateTheApp => 'Atualize o aplicativo';

  @override
  String get inWardrobe => 'No guarda-roupa';

  @override
  String get coinShort => 'Falta 1 moeda';

  @override
  String argCoinsShort(Object arg1) {
    return 'Faltam $arg1 moedas';
  }

  @override
  String get remove => 'Remover';

  @override
  String get equip => 'Equipar';

  @override
  String get buy => 'Comprar';

  @override
  String get closeSelection => 'Fechar seleção';

  @override
  String get owned => 'Adquirido';

  @override
  String get refresh => 'Atualizar';

  @override
  String get syncingYourJourney => 'Sincronizando jornada…';

  @override
  String get syncNow => 'Sincronizar agora';

  @override
  String get restoreAndSyncYourJourney => 'Restaurar e sincronizar jornada';

  @override
  String get turnOnJourneySync => 'Ativar sincronização da jornada';

  @override
  String get syncYourJourney => 'Sincronizar sua jornada?';

  @override
  String get yourSupabaseAccountWillStore => 'Sua conta no Supabase guardará metas, estimativas de gasto, consumo e horários, abstinência, atividades e resultados, aparência, avatar e som. Motivos, gatilhos e intensidades ficam neste aparelho.\n\nRegistros de aparelhos diferentes serão somados. Vale a primeira meta salva na conta. Ao pausar, os dados já enviados continuam na conta e as mudanças locais aguardam a retomada.';

  @override
  String get turnOn => 'Ativar';

  @override
  String get syncPendingYourLocalData => 'Sincronização pendente. Seus dados locais estão disponíveis. Vamos tentar de novo.';

  @override
  String get couldNotTurnOnSync => 'Não foi possível ativar a sincronização. Tente novamente.';

  @override
  String get noJourneyWasFoundYou => 'Nenhuma jornada encontrada. Você pode começar abaixo.';

  @override
  String get journeySynced => 'Jornada sincronizada.';

  @override
  String get pauseOnThisDevice => 'Pausar neste aparelho';

  @override
  String get puzzle => 'Puzzle';

  @override
  String get breathing => 'Respiração';

  @override
  String get duringTheGuidedBreakThe => 'Na pausa guiada, o círculo ajuda a acompanhar a respiração. Experimente no seu ritmo.';

  @override
  String get atYourOwnPace => 'No seu ritmo';

  @override
  String get wellDone => 'Muito bem';

  @override
  String get breatheIn240 => 'Inspire';

  @override
  String get breatheOut241 => 'Solte o ar';

  @override
  String get replayPreview => 'Repetir prévia';

  @override
  String get pathCompleteInYourJourney => 'Caminho completo! Na jornada, você pode seguir para outro desafio quando quiser.';

  @override
  String get turnTheMiddlePieceTo => 'Gire a peça do meio para ligar as setas. Na jornada, há sempre uma nova fase, sem limite de tempo.';

  @override
  String get optionalPreviewItDoesNot => 'Prévia opcional. Não registra atividade nem dá moedas.';

  @override
  String solvingAPuzzleEarnsArg(Object arg1) {
    return 'Resolver um puzzle vale $arg1 moedas na missão do dia.';
  }

  @override
  String get solvePuzzlesAndTakeBreaks => 'Resolva puzzles e faça pausas para ganhar moedas e trocar por acessórios.';

  @override
  String get feelFreeToTryThings => 'Você pode experimentar à vontade nesta prévia.';

  @override
  String get yourDailyTarget => 'Sua meta diária';

  @override
  String get yourVapeFreeTime => 'Seu tempo sem vape';

  @override
  String aimForArgFewerPuffs(Object arg1) {
    return 'Meta de $arg1 a menos por dia.';
  }

  @override
  String get adjustThePuffLimitBelow => 'Ajuste o limite de puffs abaixo.';

  @override
  String get whenYouFinish => 'Ao concluir';

  @override
  String get yourTimerStartsWhenYou => 'Seu contador começa ao concluir a configuração. Seu histórico fica salvo, mesmo se você recomeçar.';

  @override
  String get noticingWhenYouVapeIs => 'Perceber quando você usa o vape é um passo para retomar suas escolhas.';

  @override
  String get ifYouWantToTrack => 'Se quiser acompanhar seus gastos, volte à etapa de consumo e informe o valor de uma compra.';

  @override
  String get seeHowMuchVapingCosts => 'Veja quanto o vape representa no seu orçamento a cada mês.';

  @override
  String get whenACravingHitsThink => 'Quando bater a vontade, lembre de quem você quer ter por perto.';

  @override
  String get setAsideAMomentIn => 'Reserve um momento do seu dia para cuidar de você.';

  @override
  String get useTodaySEstimateAs => 'Use a estimativa de hoje como referência para acompanhar seu progresso.';

  @override
  String get logWhenYouVapeTo => 'Registre quando usar o vape para perceber em quais momentos ele entra na rotina.';

  @override
  String get trackYourEstimatedSpendingIn => 'Acompanhe a estimativa de gastos na aba Progresso.';

  @override
  String get useYourEntriesToSee => 'Use seus registros para perceber como o consumo muda ao longo do tempo.';

  @override
  String get spendYourBreakDoingSomething => 'Passe a pausa fazendo algo com alguém que você quer ter por perto.';

  @override
  String get takeABreakDuringThe => 'Separe uma pausa do dia para observar como você se sente.';

  @override
  String get useYourEntriesToFollow => 'Use seus registros para acompanhar pequenas mudanças ao longo dos dias.';

  @override
  String get takeItOneStepAt => 'Um passo de cada vez para reduzir ou deixar o vape, com apoio nos momentos de vontade.';

  @override
  String get letSAdjustYourTracking => 'Vamos ajustar o acompanhamento ao que você quer fazer agora.';

  @override
  String get aPenguinOfYourOwn => 'Um pinguim pra chamar de seu';

  @override
  String get tryAccessoriesOnYourJourney => 'Experimente os acessórios do seu companheiro de jornada.';

  @override
  String argThisHelpsSetYour(Object arg1) {
    return '$arg1 Isso ajuda a definir seu ponto de partida.';
  }

  @override
  String get whatMotivatesYouMost => 'O que mais te motiva?';

  @override
  String get chooseTheReasonYouWant => 'Escolha o motivo que você quer levar para o seu plano.';

  @override
  String get havingMoreFreedom => 'Ter mais liberdade';

  @override
  String get takingCareOfMyWell => 'Cuidar do meu bem-estar';

  @override
  String get spendingLess => 'Gastar menos';

  @override
  String get beingThereForThePeople => 'Estar presente para quem amo';

  @override
  String get optionalYourAnswerStaysOn => 'Resposta opcional, guardada neste aparelho até você concluir.';

  @override
  String get whatHelpsWhenACraving => 'O que ajuda na hora da vontade?';

  @override
  String get tryBothOptionsAndLeave => 'Experimente as duas opções e deixe aberta a que quer tentar primeiro.';

  @override
  String yourCurrentEstimatedSpendingOver(Object arg1) {
    return 'Seu gasto atual estimado em 30 dias é de $arg1.';
  }

  @override
  String get yourPlanToCutDown => 'Seu plano para reduzir';

  @override
  String get yourPlanToQuitVaping => 'Seu plano para deixar o vape';

  @override
  String argPuffsPerDay(Object arg1) {
    return '$arg1 puffs por dia';
  }

  @override
  String get timerStartsToday => 'Contador a partir de hoje';

  @override
  String get logPuffsInTodayAnd => 'Registre em Hoje e acompanhe o consumo em relação à sua meta.';

  @override
  String get trackYourVapeFreeTime => 'Acompanhe seu tempo sem vape e seus registros na aba Progresso.';

  @override
  String get optionalCommunity => 'Comunidade opcional';

  @override
  String get xpRankingsForPeopleAged => 'Ranking de XP para maiores de 18 anos. Você escolhe participar e pode usar um nome neutro. Seus registros ficam privados.';

  @override
  String stepArgOfArg(Object arg1, Object arg2) {
    return 'Etapa $arg1 de $arg2';
  }

  @override
  String get couldNotSaveThisStep => 'Não foi possível guardar esta etapa no aparelho.';

  @override
  String get checkPricesAndTermsBefore => 'Confira os valores e as condições antes de decidir. Salvar o plano não gera cobrança.';

  @override
  String get saveMyPlanAndSee => 'Salvar meu plano e ver assinatura';

  @override
  String get skipQuestion => 'Pular pergunta';

  @override
  String get breathingForYourFirstBreak => 'Respiração para a primeira pausa';

  @override
  String get pathsForYourFirstBreak => 'Caminhos para a primeira pausa';

  @override
  String get openTheGuidedBreakIn => 'Abra a pausa guiada em Hoje. Se preferir mudar de foco, os puzzles ficam no mesmo lugar.';

  @override
  String get openPathsInTodayYou => 'Abra Caminhos em Hoje. Você pode jogar novos desafios quando quiser.';

  @override
  String get missionsThatEarnAccessories => 'Missões que viram acessórios';

  @override
  String get earnCoinsFromPuzzlesAnd => 'Ganhe moedas com puzzles e pausas. Escolha novas peças para o seu pinguim.';

  @override
  String get fullAccess => 'Acesso completo';

  @override
  String get planCurrentlyUnavailable => 'Plano indisponível no momento';

  @override
  String get theStoreHasNotConfirmed => 'A loja ainda não confirmou acesso ativo. Aguarde a confirmação ou tente restaurar suas compras.';

  @override
  String get purchaseCanceledNothingChanged => 'Compra cancelada. Nenhuma alteração foi feita.';

  @override
  String get couldNotCompleteThePurchase => 'Não foi possível concluir a compra. Tente novamente.';

  @override
  String startArg(Object arg1) {
    return 'Começar $arg1';
  }

  @override
  String get subscribe => 'Assinar';

  @override
  String get subscriptionsUnavailable => 'Assinaturas indisponíveis';

  @override
  String get yourSubscriptionRenewsAutomaticallyCancel => 'A assinatura será renovada automaticamente. Cancele quando quiser nos ajustes da loja.';

  @override
  String get privacy => 'Privacidade';

  @override
  String get termsOfUse => 'Termos de uso';

  @override
  String get couldNotLoadPlansTry => 'Não foi possível carregar os planos. Tentar novamente';

  @override
  String get settings => 'Configurações';

  @override
  String get shopAndWardrobe => 'Loja e guarda-roupa';

  @override
  String get myJourney => 'Minha jornada';

  @override
  String get monthlyRecaps => 'Retrospectivas';

  @override
  String get yourMonthOneStepAt => 'Seu mês, um passo de cada vez';

  @override
  String get yourHabitsDays => 'SEU RITMO · 7 DIAS';

  @override
  String get howWeCalculateYourHabits => 'Como seu ritmo é calculado';

  @override
  String get aLookAtYourJourney => 'Uma leitura da sua jornada';

  @override
  String get weUseTheLastFull => 'Usamos os últimos 7 dias completos, sem incluir hoje. No modo reduzir, 70% considera o avanço da estimativa inicial até a meta do dia; 30%, os dias dentro da meta. No modo parar, 70% considera o tempo registrado sem vape; 30%, os dias completos da sequência.\n\nSão necessários 3 dias com dados. Dias desconhecidos não viram zero. As fases refletem o ritmo recente e podem mudar; não apagam conquistas. Não é uma avaliação de saúde.';

  @override
  String get gotIt => 'Entendi';

  @override
  String get eachDayHelpsRevealYour => 'Cada dia ajuda a revelar seu ritmo.';

  @override
  String get oneStepAtATime => 'Um passo de cada vez. Continue no seu ritmo.';

  @override
  String get yourJourneyContinuesOneDay => 'Seu caminho continua. Um dia de cada vez.';

  @override
  String recentHabitsArg(Object arg1) {
    return 'Ritmo recente: $arg1';
  }

  @override
  String get waitingForThreeFullDays => 'Aguardando três dias completos com dados';

  @override
  String argOfDaysWithData(Object arg1, Object arg2) {
    return '$arg1 de 7 dias com dados$arg2';
  }

  @override
  String argOfDaysToReveal(Object arg1) {
    return '$arg1 de 3 dias para revelar seu ritmo';
  }

  @override
  String get waitAMomentAndTry => 'Aguarde um instante e tente novamente.';

  @override
  String get logged => 'Registrado';

  @override
  String get couldNotLogThisEntry => 'Não foi possível registrar. Tente novamente.';

  @override
  String get logPuff => 'Registrar puff';

  @override
  String get logAPuffNow => 'Registrar um puff agora?';

  @override
  String get thisEntryWillBeAdded => 'O registro entra na sua jornada de hoje.';

  @override
  String get yourMonthIsUnderway => 'Seu mês está acontecendo';

  @override
  String get yourFirstRecapAppearsAt => 'Sua primeira retrospectiva aparece quando um mês com registros terminar.';

  @override
  String get reviewMyMonth => 'Rever meu mês';

  @override
  String yourArgOnDesvape(Object arg1) {
    return 'Seu $arg1 no DesVape';
  }

  @override
  String get oneStepAtATime375 => 'Um passo\nde cada vez';

  @override
  String get aStoryToldThroughYour => 'Uma história feita com seus registros.';

  @override
  String get puffsLogged => 'Puffs registrados';

  @override
  String argArgDaysWithoutData(Object arg1, Object arg2) {
    return '$arg1 $arg2. Dias sem dados não contam como zero.';
  }

  @override
  String get loggedDailyAverage => 'Média diária registrada';

  @override
  String get comparedWithThePreviousMonth => 'Em relação ao mês anterior, com todos os dias registrados nos dois meses.';

  @override
  String get breaksYouConfirmed => 'Pausas que você confirmou.';

  @override
  String get bestStreakThisMonth => 'Melhor sequência no mês';

  @override
  String timeWithinThisMonthAll(Object arg1) {
    return 'Tempo dentro deste mês. Acumulado: $arg1.';
  }

  @override
  String get consistencyThisMonth => 'Consistência no mês';

  @override
  String get yourLongestStreakOfLogged => 'Sua maior sequência de dias registrados dentro da meta.';

  @override
  String get timeWithTheMostEntries => 'Período com mais registros';

  @override
  String get aTimeToNoticeWithout => 'Um horário para observar com cuidado, sem cobrança.';

  @override
  String argStartsHere(Object arg1) {
    return '$arg1 começa daqui.';
  }

  @override
  String get oneStepAtATime394 => 'Um passo\nde cada vez.';

  @override
  String get whatYouWentThroughIs => 'O que você viveu faz parte da sua jornada.';

  @override
  String get shareMyMonth => 'Compartilhar meu mês';

  @override
  String get previewSocialSharingIsNot => 'Prévia • envio para redes sociais ainda não disponível';

  @override
  String myArg(Object arg1) {
    return 'Meu $arg1';
  }

  @override
  String argMyBestStreak(Object arg1) {
    return '$arg1\nMinha melhor sequência';
  }

  @override
  String argArgOfConsistency(Object arg1, Object arg2) {
    return '$arg1 $arg2 de consistência';
  }

  @override
  String get oneStepAtATime401 => 'Um passo de cada vez.';

  @override
  String get off => 'Desligadas';

  @override
  String argPerDay(Object arg1) {
    return '$arg1 por dia';
  }

  @override
  String get remindersAtAmPmAnd => 'Lembretes às 9h, 15h e/ou 20h, conforme a frequência. Sem cobrança.';

  @override
  String get notificationsWereNotAuthorizedYou => 'As notificações não foram autorizadas. Você pode permitir nos Ajustes do sistema.';

  @override
  String get openSettingsDesvapeNotifications => 'Abra Ajustes → DesVape → Notificações.';

  @override
  String get openSettings => 'Abrir Ajustes';

  @override
  String get account => 'Conta';

  @override
  String signInMethodArg(Object arg1) {
    return 'Acesso: $arg1';
  }

  @override
  String get changePassword => 'Alterar senha';

  @override
  String get weSentYouALink => 'Enviamos um link para definir uma nova senha.';

  @override
  String get couldNotSend => 'Não foi possível enviar';

  @override
  String get notifications => 'Notificações';

  @override
  String get mascotAndExperience => 'Mascote e experiência';

  @override
  String get subscription => 'Assinatura';

  @override
  String get desvapeAccessActive => 'DesVape • acesso ativo';

  @override
  String get subscriptionNotYetVerified => 'Assinatura ainda não verificada';

  @override
  String get seePlans => 'Ver planos';

  @override
  String get yourSubscriptionIsActive => 'Sua assinatura está ativa.';

  @override
  String get noActiveSubscriptionWasFound => 'Nenhuma assinatura ativa foi encontrada para esta conta.';

  @override
  String get couldNotVerifyYourPurchases => 'Não foi possível verificar suas compras. Confira sua conexão e tente novamente. Nenhuma compra foi alterada.';

  @override
  String get manageSubscriptionInTheStore => 'Gerenciar assinatura na loja';

  @override
  String get privacyAndData => 'Privacidade e dados';

  @override
  String get whereIsMyDataStored => 'Onde meus dados ficam?';

  @override
  String get yourData => 'Seus dados';

  @override
  String get yourJourneyIsKeptSeparate => 'Sua jornada fica separada por conta. Se ativar a sincronização, metas, gastos estimados, consumo e horários, abstinência, atividades, resultados, aparência, avatar e som são guardados no Supabase. Motivos, gatilhos e intensidades ficam neste aparelho. O Supabase gerencia e-mail, sessão, nome e foto privada.';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get exportData => 'Exportar dados';

  @override
  String get comingInAFutureUpdate => 'Disponível em uma próxima etapa';

  @override
  String get about => 'Sobre';

  @override
  String get support => 'Suporte';

  @override
  String get language => 'Idioma';

  @override
  String get alcohol => 'Álcool';

  @override
  String coinCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString moedas',
      one: '1 moeda',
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
      other: '$countString participantes',
      one: '1 participante',
    );
    return '$_temp0';
  }

  @override
  String penguinAlias(String code) {
    return 'Pinguim $code';
  }

  @override
  String get progressFirstSteps => 'Primeiros passos';

  @override
  String get progressFindingPace => 'Encontrando ritmo';

  @override
  String get progressConsistency => 'Ganhando constância';

  @override
  String get progressSteady => 'Ritmo firme';

  @override
  String get progressGettingStarted => 'Sua jornada está começando';

  @override
  String progressNextStage(String stage) {
    return ' · Próximo: $stage';
  }

  @override
  String get billingMonth => 'mês';

  @override
  String get billingThreeMonths => '3 meses';

  @override
  String freeWeeks(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString semanas grátis',
      one: '1 semana grátis',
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
      other: '$countString meses grátis',
      one: '1 mês grátis',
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
      other: '$countString anos grátis',
      one: '1 ano grátis',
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
      other: '$countString dias com registro',
      one: '1 dia com registro',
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
      other: '$countString dias de consistência',
      one: '1 dia de consistência',
    );
    return '$_temp0';
  }

  @override
  String get reminderChannel => 'Lembretes de pausa';

  @override
  String get reminderMorning1 => 'Um novo dia, no seu ritmo. Qual será sua primeira pausa?';

  @override
  String get reminderMorning2 => 'Seu motivo continua com você. Reserve um instante para lembrá-lo.';

  @override
  String get reminderMorning3 => 'Que tal começar com uma pausa antes do próximo puff?';

  @override
  String get reminderMorning4 => 'Não precisa resolver o dia inteiro. Cuide do próximo passo.';

  @override
  String get reminderMorning5 => 'Deixe uma atividade à mão para quando a vontade aparecer.';

  @override
  String get reminderAfternoon1 => 'Uma pausa cabe no meio do dia. Quer respirar por um minuto?';

  @override
  String get reminderAfternoon2 => 'Se a vontade chegou, uma atividade curta pode ocupar sua atenção.';

  @override
  String get reminderAfternoon3 => 'Como está sua tarde? Registre seu ritmo, sem cobrança.';

  @override
  String get reminderAfternoon4 => 'Seu próximo passo pode ser pequeno. Escolha o que ajuda agora.';

  @override
  String get reminderAfternoon5 => 'Quer mudar o foco? Há uma partida curta esperando por você.';

  @override
  String get reminderEvening1 => 'Antes de encerrar o dia, reconheça uma pausa que fez diferença.';

  @override
  String get reminderEvening2 => 'Se hoje foi difícil, seu caminho continua. Um passo de cada vez.';

  @override
  String get reminderEvening3 => 'A vontade apareceu? Você pode abrir seus motivos e fazer uma pausa.';

  @override
  String get reminderEvening4 => 'Reserve um momento tranquilo para olhar seu progresso de hoje.';

  @override
  String get reminderEvening5 => 'Não precisa fazer tudo agora. Escolha uma pequena pausa para esta noite.';

  @override
  String get accessoryPinkBeanie => 'Gorro rosa';

  @override
  String get accessorySunglasses => 'Óculos escuros';

  @override
  String get accessoryScarf => 'Cachecol';

  @override
  String get accessoryLilacBeanie => 'Gorro lilás';

  @override
  String get accessoryBlueCap => 'Boné azul';

  @override
  String get accessoryDuckHat => 'Chapéu de patinho';

  @override
  String get accessoryPinkBow => 'Laço rosa';

  @override
  String get accessoryGoldCrown => 'Coroa dourada';

  @override
  String get accessoryHeartGlasses => 'Óculos de coração';

  @override
  String get accessoryRoundGlasses => 'Óculos redondos';

  @override
  String get accessoryPinkScarf => 'Cachecol rosa';

  @override
  String get accessoryLilacScarf => 'Cachecol lilás';

  @override
  String get accessoryBowTie => 'Gravata borboleta';

  @override
  String get accessoryHeartNecklace => 'Colar de coração';

  @override
  String get accessoryRainbowScarf => 'Cachecol arco-íris';

  @override
  String get accessoryMirroredGlasses => 'Óculos esportivos espelhados estilo Juliet';

  @override
  String get accessorySportGlasses => 'Óculos esportivos';

  @override
  String get accessoryGoldChain => 'Corrente dourada';

  @override
  String get accessorySilverChain => 'Corrente prateada';

  @override
  String get accessoryBlackFlatCap => 'Boné preto de aba reta';

  @override
  String get accessoryRedBackwardCap => 'Boné vermelho para trás';

  @override
  String get accessoryBrazilBucketHat => 'Chapéu bucket verde e amarelo';

  @override
  String get accessoryBlackBeanie => 'Gorro preto';

  @override
  String get accessoryDarkPlaidScarf => 'Cachecol xadrez escuro';

  @override
  String get accessorySantaHat => 'Gorro de Papai Noel';

  @override
  String get accessoryReindeerAntlers => 'Chifres de rena';

  @override
  String get accessoryCowboyHat => 'Chapéu de cowboy';

  @override
  String get accessoryGamerHeadset => 'Fone gamer';

  @override
  String get accessoryFuturisticVisor => 'Visor futurista';

  @override
  String get accessoryWizardHat => 'Chapéu de mago';

  @override
  String get accessoryIcedChain => 'Corrente cravejada';

  @override
  String get accessorySpaceHelmet => 'Capacete espacial';

  @override
  String get accessorySantaBeard => 'Barba de Papai Noel';

  @override
  String recapRecordedSummary(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString dias com registro',
      one: '1 dia com registro',
    );
    return '$_temp0. Dias sem dados não contam como zero.';
  }

  @override
  String missionProgress(int steps, int target) {
    final intl.NumberFormat stepsNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String stepsString = stepsNumberFormat.format(steps);
    final intl.NumberFormat targetNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return '$stepsString de $targetString';
  }

  @override
  String get recapLower => 'menor';

  @override
  String get recapHigher => 'maior';

  @override
  String get authenticatedAccount => 'conta autenticada';

  @override
  String addedCoins(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString moedas',
      one: '1 moeda',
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
  String get signInSeparator => 'ou';

  @override
  String communityRank(int position) {
    final intl.NumberFormat positionNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String positionString = positionNumberFormat.format(position);

    return '$positionStringº';
  }

  @override
  String communityXp(int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String xpString = xpNumberFormat.format(xp);

    return '$xpString XP';
  }
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr(): super('pt_BR');

  @override
  String get reasonsPrivate => 'Só seus. Guardados neste aparelho.';

  @override
  String get reasonsEmpty => 'O que faz essa jornada valer a pena para você?';

  @override
  String get reasonLabel => 'Meu motivo';

  @override
  String get removeReason => 'Remover motivo';

  @override
  String get addReason => 'Adicionar motivo';

  @override
  String get saveReasons => 'Guardar meus motivos';

  @override
  String get editReasons => 'Editar meus motivos';

  @override
  String get rememberYourReasons => 'Lembre por que você começou';

  @override
  String get mascotSoundLabel => 'Som do pinguim';

  @override
  String get mascotSoundHint => 'Um piu discreto ao tocar.';

  @override
  String get recentPuffsLess => 'Nos últimos 3 dias completos, menos puffs que nos 3 anteriores.';

  @override
  String get recentPuffsMore => 'Nos últimos 3 dias completos, mais puffs que nos 3 anteriores. Um dia de cada vez.';

  @override
  String get recentPuffsSteady => 'Seu total de puffs se manteve estável nos últimos dois períodos de 3 dias.';

  @override
  String get puffTimingTitle => 'Quando você mais vapeia';

  @override
  String get puffTimingEmpty => 'Continue registrando para descobrir seus horários de maior uso.';

  @override
  String get puffTimingScope => 'Registros com horário · todo o histórico';

  @override
  String get puffTimingBalanced => 'Sem predomínio';

  @override
  String get puffTimingBalancedBody => 'Não há um período de maior uso definido.';

  @override
  String get puffTimingOvernight => 'Madrugada';

  @override
  String get puffTimingMorning => 'Manhã';

  @override
  String get puffTimingAfternoon => 'Tarde';

  @override
  String get puffTimingEvening => 'Noite';

  @override
  String get puffTimingOvernightBody => 'A madrugada é o seu período de maior uso.';

  @override
  String get puffTimingMorningBody => 'A manhã é o seu período de maior uso.';

  @override
  String get puffTimingAfternoonBody => 'A tarde é o seu período de maior uso.';

  @override
  String get puffTimingEveningBody => 'A noite é o seu período de maior uso.';

  @override
  String get authConfigMissing => 'Este build está sem a configuração da conta. Inicie o app com config/local.json.';

  @override
  String get authStorageUnavailable => 'Não foi possível acessar a sessão segura. No iOS Simulator, reinstale o build assinado com Keychain habilitado e reabra o app. Seus dados não foram apagados.';

  @override
  String get authStartupFailed => 'Não foi possível iniciar o serviço de conta. Feche e reabra o app. Se continuar, confira a configuração do build.';

  @override
  String get authCompleteFields => 'Preencha os campos válidos abaixo para continuar.';

  @override
  String get authEmailTitle => 'Confira seu e-mail';

  @override
  String get authSignupSent => 'Enviamos as instruções de confirmação para:';

  @override
  String get authSignupInstructions => 'Abra o link no mesmo aparelho em que iniciou o cadastro. Confira também o spam. Se este e-mail já tiver conta, tente entrar ou recuperar a senha.';

  @override
  String get authRecoverySent => 'Se houver uma conta com este e-mail, enviaremos um link para redefinir a senha. Confira também o spam.';

  @override
  String get authBackToForm => 'Usar outro e-mail';

  @override
  String get authNetworkError => 'Não foi possível conectar. Confira sua internet e tente novamente.';

  @override
  String get authInvalidCredentials => 'E-mail ou senha incorretos. Confira e tente novamente.';

  @override
  String get authUnconfirmed => 'Confirme seu e-mail antes de entrar. Procure a mensagem de confirmação na caixa de entrada ou no spam.';

  @override
  String get authRateLimit => 'Muitas tentativas em pouco tempo. Aguarde alguns minutos antes de tentar novamente.';

  @override
  String get authPasswordRejected => 'A senha não atende aos requisitos ou é igual à anterior. Escolha outra senha mais forte.';

  @override
  String get authSignupUnavailable => 'O cadastro por e-mail está indisponível no momento. Tente novamente mais tarde.';

  @override
  String get authEmailRejected => 'Este e-mail não pode receber o cadastro. Confira o endereço ou tente outro e-mail.';

  @override
  String get authExistingAccount => 'Já existe uma conta com este e-mail. Entre ou recupere sua senha.';

  @override
  String get authExpiredLink => 'Este link expirou ou não pôde ser validado. Solicite outro e abra no mesmo aparelho.';

  @override
  String get authPasswordRequired => 'Informe sua senha.';

  @override
  String get progressRecentSummary => 'Sua evolução, dia após dia.';

  @override
  String get chartNoDataHint => 'Os dias sem registro ficam vazios.';

  @override
  String get appName => 'DesVape';

  @override
  String get signIn => 'Entrar';

  @override
  String get signUp => 'Criar conta';

  @override
  String get recoverAccount => 'Recuperar senha';

  @override
  String get newPassword => 'Nova senha';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Senha';

  @override
  String get confirmPassword => 'Confirmar senha';

  @override
  String get authHeadline => 'Seu próximo passo\ncomeça aqui.';

  @override
  String get authSubtitle => 'Uma conta sua. Uma jornada no seu ritmo.';

  @override
  String get emailInvalid => 'Informe um e-mail válido.';

  @override
  String get passwordInvalid => 'Use de 8 a 128 caracteres.';

  @override
  String get passwordMismatch => 'As senhas precisam ser iguais.';

  @override
  String get authError => 'Não foi possível concluir. Confira os dados e sua conexão.';

  @override
  String get credentialsError => 'Confira e-mail e senha. Se necessário, confirme seu e-mail.';

  @override
  String get authEmailSent => 'Confira seu e-mail para continuar. Se houver uma conta elegível, você receberá as instruções.';

  @override
  String get sendRecovery => 'Enviar instruções';

  @override
  String get savePassword => 'Salvar nova senha';

  @override
  String get forgotPassword => 'Esqueci minha senha';

  @override
  String get authSetup => 'A conexão com a conta está indisponível. Confira a configuração do app e reinicie.';

  @override
  String get guestAccess => 'Continuar sem conta · desenvolvimento';

  @override
  String get signOut => 'Sair da conta';

  @override
  String get guestAccount => 'Modo local de desenvolvimento';

  @override
  String get accountEmailHint => 'A sincronização da jornada é opcional e pode ser ativada nas Configurações.';

  @override
  String get profilePending => 'Alterações locais aguardando sincronização.';

  @override
  String get syncProfile => 'Sincronizar perfil';

  @override
  String get profileSyncError => 'Não foi possível sincronizar agora. Seus dados locais foram mantidos.';

  @override
  String get changePhoto => 'Alterar foto';

  @override
  String get photoConfirm => 'Usar esta foto';

  @override
  String get photoPreview => 'Sua foto';

  @override
  String get photoError => 'Não foi possível usar a foto. Confira a permissão da galeria e sua conexão.';

  @override
  String get photoHint => 'A foto será salva em sua conta. O enquadramento circular usa o centro da imagem.';

  @override
  String get accountSection => 'Sua conta';

  @override
  String get freePlanLabel => 'Plano Free';

  @override
  String get photoSignIn => 'Entre em uma conta para adicionar sua foto.';

  @override
  String get blockTitle => 'Um espaço para cada peça.';

  @override
  String get blockHint => 'Encaixe todas as peças nos espaços.';

  @override
  String get blockRound => 'Rodada';

  @override
  String get blockPlaced => 'Peça encaixada';

  @override
  String get blockRetry => 'Jogar outro puzzle';

  @override
  String get blockNoFit => 'Essa peça não cabe aqui. Tente outro espaço.';

  @override
  String get blockEnd => 'A vontade passou?';

  @override
  String get blockOption => 'Puzzle de encaixe';

  @override
  String get blockOptionHint => 'Uma forma de cada vez · 30–60 segundos';

  @override
  String get blockNext => 'Próxima rodada';

  @override
  String get blockDone => 'Tudo se encaixou.';

  @override
  String get plusPill => 'Plus ✦';

  @override
  String get premiumUnavailable => 'O Plus ainda não está disponível para compra. Explore a prévia sem cobrança.';

  @override
  String get mascotAlt => 'Companheiro DesVape';

  @override
  String get logoutHint => 'Os registros ficam neste aparelho e reaparecem ao entrar nesta mesma conta.';

  @override
  String get profileNameOnly => 'Nome';

  @override
  String get profileSynced => 'Perfil sincronizado';

  @override
  String get plusHome => 'Conhecer DesVape Plus';

  @override
  String get plusHomeHint => 'Uma prévia do próximo passo';

  @override
  String get personalSection => 'Seu perfil';

  @override
  String get editPersonal => 'Editar perfil';

  @override
  String get nameLabel => 'Como podemos chamar você?';

  @override
  String get nameHint => 'Seu nome ou apelido';

  @override
  String get personalHint => 'Só neste aparelho. Você pode deixar o nome em branco.';

  @override
  String get avatarLabel => 'Escolha seu símbolo';

  @override
  String get avatarWind => 'Vento';

  @override
  String get avatarHorizon => 'Horizonte';

  @override
  String get avatarSpark => 'Centelha';

  @override
  String get avatarTide => 'Maré';

  @override
  String get savePersonal => 'Salvar perfil';

  @override
  String get invalidName => 'Use até 40 caracteres, sem quebras de linha.';

  @override
  String get appearanceSystem => 'Automático';

  @override
  String get appearanceLight => 'Claro';

  @override
  String get appearanceDark => 'Escuro';

  @override
  String get saveAppearance => 'Usar esta aparência';

  @override
  String get personalFallback => 'Seu espaço';

  @override
  String get personalSaved => 'Perfil atualizado';

  @override
  String get fittingOption => 'Encaixar as peças';

  @override
  String get fittingHint => 'Um pequeno mosaico · até 2 minutos';

  @override
  String get fittingTitle => 'Cada peça, no seu lugar.';

  @override
  String get fittingInstruction => 'Escolha uma peça e toque no espaço com a mesma forma. Ou arraste para encaixar.';

  @override
  String get fittingFinished => 'Tudo se encaixou. Como você está?';

  @override
  String get fittingTimeUp => 'Pode deixar assim. Como você está?';

  @override
  String get fittingPiece => 'Peça';

  @override
  String get fittingSlot => 'Espaço';

  @override
  String get fittingPlaced => 'Encaixado';

  @override
  String get fittingSelected => 'Selecionada';

  @override
  String get fittingNext => 'Próximo mosaico';

  @override
  String get fittingStage => 'Mosaico';

  @override
  String get plusBenefitTitle => 'Mais apoio para o seu caminho.';

  @override
  String get plusBenefitBody => 'Novas formas de pausar, entender seu ritmo e seguir com intenção.';

  @override
  String get plusPreviewNote => 'Em planejamento · nada será cobrado';

  @override
  String get plusFreeNote => 'Nome, avatar, temas e ferramentas atuais continuam gratuitos.';

  @override
  String get plansTitle => 'Planos';

  @override
  String get plansPreview => 'Prévia · sem cobrança';

  @override
  String get plansHeading => 'Mais possibilidades.\nNo seu tempo.';

  @override
  String get plansNotice => 'Todos os recursos atuais continuam disponíveis. O Premium ainda está em planejamento.';

  @override
  String get freePlan => 'Gratuito';

  @override
  String get availableNow => 'Disponível hoje';

  @override
  String get premiumPlan => 'DesVape Plus';

  @override
  String get plannedLabel => 'Planejado';

  @override
  String get premiumNotice => 'Recursos propostos, ainda não disponíveis. Preços e condições serão definidos antes do lançamento.';

  @override
  String get freeTracking => 'Registro de puffs e desfazer';

  @override
  String get freeTimer => 'Tempo sem vape e retomadas';

  @override
  String get freeProgress => 'Gráficos, histórico e conquistas atuais';

  @override
  String get freeCraving => 'Respiração, memória e encaixe';

  @override
  String get premiumHistory => 'Análises e filtros de histórico';

  @override
  String get premiumAchievements => 'Conquistas avançadas';

  @override
  String get premiumPersonalization => 'Temas exclusivos e novas distrações';

  @override
  String get premiumGuidance => 'Plano guiado';

  @override
  String get keepFree => 'Continuar com o gratuito';

  @override
  String get viewPlans => 'Conhecer os planos';

  @override
  String get appearanceLabel => 'Aparência';

  @override
  String get systemAppearance => 'Automática · acompanha o sistema';

  @override
  String get chartDetails => 'Como ler os gráficos';

  @override
  String get chartReduceShort => 'Puffs por dia · traço = meta';

  @override
  String get chartQuitShort => 'Puffs por dia · hoje parcial';

  @override
  String get mapShort => '28 dias · toque para ver';

  @override
  String get chartEmptyKey => 'Vazio: sem informação · verde forte: zero';

  @override
  String get chartTimeEmptyKey => 'Vazio: sem intervalo registrado';

  @override
  String get previousSession => 'Sequência anterior';

  @override
  String get olderSession => 'Sequência encerrada';

  @override
  String get showAchievements => 'Ver conquistas';

  @override
  String get focusTitle => 'Seu passo agora';

  @override
  String get focusScheduled => 'Seu começo está marcado. Conheça uma pausa que combine com você.';

  @override
  String get focusFirstHour => 'Uma hora de cada vez. Você pode começar por uma pausa.';

  @override
  String get focusPause => 'Se a vontade vier, escolha uma pausa.';

  @override
  String get focusObserve => 'Observe seu ritmo. Registre sem se julgar.';

  @override
  String get focusContinue => 'Hoje foi difícil. O próximo passo ainda é seu.';

  @override
  String get openSupport => 'Encontrar uma pausa';

  @override
  String get journeyNarrativeTitle => 'Seu caminho está aqui.';

  @override
  String get journeyNarrativeEmpty => 'O primeiro passo já aconteceu: você escolheu começar.';

  @override
  String journeyNarrative(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você atravessou $countString vontades. Cada pausa faz parte da sua história.',
      one: 'Você atravessou uma vontade. Esse passo faz parte da sua história.',
    );
    return '$_temp0';
  }

  @override
  String get journeyHistoryNote => 'Recomeçar não apaga o que veio antes.';

  @override
  String get showOlderSessions => 'Ver sequências anteriores';

  @override
  String get showFewerSessions => 'Mostrar menos';

  @override
  String get recentChartCaption => 'Uma semana do seu caminho';

  @override
  String get supportHeading => 'Vamos passar por isso juntos.';

  @override
  String get supportSubtitle => 'Escolha algo para ocupar os próximos minutos.';

  @override
  String get breathingOption => 'Respirar por 60 segundos';

  @override
  String get breathingHint => 'Um ritmo tranquilo, sem pressa.';

  @override
  String get puzzleOption => 'Distrair a mente';

  @override
  String get puzzleHint => 'Encontre os pares · até 2 minutos.';

  @override
  String get waitOption => 'Esperar 5 minutos';

  @override
  String get waitHint => 'Você não precisa resolver tudo agora.';

  @override
  String get memoryTitle => 'Um par de cada vez.';

  @override
  String get memoryInstruction => 'Toque em duas peças e encontre os 8 pares.';

  @override
  String get memoryFinished => 'Pares encontrados. Como você está?';

  @override
  String get memoryTimeUp => 'Por hoje, está bom. Como você está?';

  @override
  String get urgePassed => 'A vontade passou?';

  @override
  String get chooseAnother => 'Ainda não. Escolher outra atividade';

  @override
  String get backToSupport => 'Voltar às opções';

  @override
  String memoryHidden(int position) {
    final intl.NumberFormat positionNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String positionString = positionNumberFormat.format(position);

    return 'Peça $positionString, virada';
  }

  @override
  String memoryVisible(int position, int symbol) {
    final intl.NumberFormat positionNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String positionString = positionNumberFormat.format(position);
    final intl.NumberFormat symbolNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String symbolString = symbolNumberFormat.format(symbol);

    return 'Peça $positionString, símbolo $symbolString';
  }

  @override
  String memoryMatched(int symbol) {
    final intl.NumberFormat symbolNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String symbolString = symbolNumberFormat.format(symbol);

    return 'Par encontrado, símbolo $symbolString';
  }

  @override
  String shortDays(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString dias',
      one: '1 dia',
      zero: '0 dias',
    );
    return '$_temp0';
  }

  @override
  String milestoneRemaining(String time) {
    return 'Faltam $time nesta sequência';
  }

  @override
  String get totalCravingsLabel => 'Vontades superadas';

  @override
  String get shortBestLabel => 'Melhor sequência';

  @override
  String get shortTotalLabel => 'Tempo acumulado';

  @override
  String get lessIntensity => '0 puffs';

  @override
  String get moreIntensity => 'Mais puffs';

  @override
  String get historyMap => 'Seu ritmo, dia a dia';

  @override
  String get historyMapHint => 'Últimos 28 dias · toque em um dia para ver o detalhe.';

  @override
  String get puffChartHint => 'Puffs registrados · a marca indica a meta de cada dia. Hoje é parcial.';

  @override
  String get quitChartHint => 'Puffs registrados por dia. Zero registrado é positivo; ausência de registro não confirma zero. Hoje é parcial.';

  @override
  String get heatmapPuffLegend => 'Menos puffs = verde mais forte. Zero registrado recebe o maior destaque.';

  @override
  String get heatmapQuitLegend => 'Menos puffs = verde mais forte. Zero registrado recebe o maior destaque.';

  @override
  String hoursRecorded(String hours) {
    return '$hours h de registro';
  }

  @override
  String get yourNumbers => 'Seu ponto de partida';

  @override
  String get preferencesSection => 'Preferências';

  @override
  String get aboutSection => 'Sobre o DesVape';

  @override
  String get localProfileLabel => 'Sua jornada';

  @override
  String get currentGoalLabel => 'Seu objetivo';

  @override
  String get recentEvolution => 'Evolução recente';

  @override
  String get tagline => 'Um passo de cada vez, no seu ritmo.';

  @override
  String get todayTab => 'Hoje';

  @override
  String get progressTab => 'Progresso';

  @override
  String get profileTab => 'Perfil';

  @override
  String get communityTab => 'Comunidade';

  @override
  String get todayTitle => 'Seu espaço para recomeçar';

  @override
  String get todaySubtitle => 'Pequenos passos também contam. Este espaço está sendo preparado para você.';

  @override
  String get previewLabel => 'Prévia · em construção';

  @override
  String get progressTitle => 'Progresso';

  @override
  String get progressDescription => 'Seu caminho poderá ser acompanhado por aqui.';

  @override
  String get goalTitle => 'Meta de hoje';

  @override
  String get goalDescription => 'Um espaço para metas que respeitem seu ritmo.';

  @override
  String get timeTitle => 'Tempo sem vape';

  @override
  String get timeDescription => 'Seu tempo será mostrado aqui quando você começar.';

  @override
  String get cravingTitle => 'Estou com vontade agora';

  @override
  String get cravingDescription => 'Em breve, pequenas atividades para fazer uma pausa.';

  @override
  String get progressPageTitle => 'Cada passo tem seu valor';

  @override
  String get progressPageDescription => 'Seu histórico e suas conquistas terão espaço aqui. Ainda não há registros nesta versão.';

  @override
  String get profilePageTitle => 'Do seu jeito';

  @override
  String get profilePageDescription => 'Suas preferências ficarão aqui. Esta versão funciona offline e não precisa de conta.';

  @override
  String get adultNotice => 'Para pessoas com 18 anos ou mais.';

  @override
  String get productNotice => 'O DesVape não oferece diagnóstico nem tratamento médico.';

  @override
  String get notFoundTitle => 'Página não encontrada';

  @override
  String get backToToday => 'Ir para Hoje';

  @override
  String get loadRetry => 'Não foi possível abrir seus dados. Tentar novamente';

  @override
  String get saveError => 'Não foi possível salvar. Seus registros anteriores continuam aqui. Tente novamente.';

  @override
  String get saving => 'Salvando…';

  @override
  String get welcomeTitle => 'Seu ritmo. Seu progresso.';

  @override
  String get welcomeBody => 'Reduza ou pare de vapear acompanhando seu progresso de forma simples.';

  @override
  String get startButton => 'Começar';

  @override
  String get continueButton => 'Continuar';

  @override
  String get backButton => 'Voltar';

  @override
  String get goalQuestion => 'Qual é seu objetivo agora?';

  @override
  String get quitGoal => 'Quero parar';

  @override
  String get reduceGoal => 'Quero reduzir';

  @override
  String get quitExplanation => 'Acompanhe seu tempo sem vape e suas conquistas.';

  @override
  String get reduceExplanation => 'Defina metas menores e reduza aos poucos.';

  @override
  String get consumptionQuestion => 'Como é seu uso hoje?';

  @override
  String get estimateHint => 'Uma estimativa já é suficiente.';

  @override
  String get puffsPerDay => 'Puffs aproximados por dia';

  @override
  String get spendPerPurchase => 'Gasto aproximado por compra ou troca';

  @override
  String get purchaseFrequency => 'Frequência de compra ou troca';

  @override
  String get weekly => 'A cada 7 dias';

  @override
  String get fortnightly => 'A cada 14 dias';

  @override
  String get monthly => 'A cada 30 dias';

  @override
  String get invalidPuffs => 'Informe um número inteiro entre 1 e 100.000.';

  @override
  String get invalidSpend => 'Informe um valor de 0 a 1.000.000,00, sem separador de milhar.';

  @override
  String get startQuestion => 'Quando você quer começar?';

  @override
  String get targetQuestion => 'Qual meta inicial parece realista?';

  @override
  String get startNow => 'Agora';

  @override
  String get startNowHint => 'O contador começa ao concluir este resumo.';

  @override
  String get chooseDate => 'Escolher uma data';

  @override
  String get futureDateHint => 'Escolha um dia futuro para começar.';

  @override
  String get targetHint => 'Sugerimos cerca de 20% a menos. Ajuste para o que parece possível para você.';

  @override
  String get dailyTarget => 'Meta máxima de puffs por dia';

  @override
  String get invalidTarget => 'Escolha uma meta entre 1 e seu consumo inicial.';

  @override
  String get summaryTitle => 'Seu ponto de partida';

  @override
  String get startJourney => 'Começar minha jornada';

  @override
  String summaryPuffs(int value) {
    final intl.NumberFormat valueNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$valueString puffs/dia',
      one: '1 puff/dia',
    );
    return 'Consumo inicial: $_temp0';
  }

  @override
  String summaryTarget(int value) {
    final intl.NumberFormat valueNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String valueString = valueNumberFormat.format(value);

    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$valueString puffs/dia',
      one: '1 puff/dia',
      zero: '0 puffs/dia',
    );
    return 'Meta inicial: $_temp0';
  }

  @override
  String summarySpend(String amount, String period) {
    return 'Gasto estimado: $amount · $period';
  }

  @override
  String summaryDate(String date) {
    return 'Início: $date';
  }

  @override
  String onboardingStep(int step) {
    final intl.NumberFormat stepNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String stepString = stepNumberFormat.format(step);

    return 'Etapa $stepString de 4';
  }

  @override
  String get todayHeading => 'Hoje, no seu ritmo';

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
      other: '$countString puffs restantes para sua meta de hoje.',
      one: '1 puff restante para sua meta de hoje.',
      zero: '0 puffs restantes para sua meta de hoje.',
    );
    return '$_temp0';
  }

  @override
  String get overTarget => 'Hoje passou da meta. Amanhã você continua.';

  @override
  String baselineComparison(String percent) {
    return 'O registro de hoje equivale a $percent% do consumo inicial estimado.';
  }

  @override
  String get recordPuff => '+ Registrar puff';

  @override
  String undoPuff(String date) {
    return 'Desfazer último registro ($date)';
  }

  @override
  String get confirmDay => 'Confirmar registros de hoje';

  @override
  String get confirmedDay => 'Registros de hoje confirmados. Você ainda pode adicionar puffs.';

  @override
  String get zeroHint => 'Nenhum puff registrado ainda. Confirme seus registros para distinguir zero consumo de um dia sem informação.';

  @override
  String get provisionalHint => 'Hoje é parcial. A meta é contabilizada ao fim do dia.';

  @override
  String cravingsToday(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString vontades atravessadas hoje',
      one: '1 vontade atravessada hoje',
      zero: '0 vontades atravessadas hoje',
    );
    return '$_temp0';
  }

  @override
  String get personalProgress => 'Seu progresso pessoal';

  @override
  String withinDays(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString dias dentro da meta',
      one: '1 dia dentro da meta',
      zero: '0 dias dentro da meta',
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
      other: '$countString dias',
      one: '1 dia',
      zero: '0 dias',
    );
    return 'Melhor sequência: $_temp0';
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
      other: '$daysString dias',
      one: '1 dia',
      zero: '0 dias',
    );
    String _temp1 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hoursString horas',
      one: '1 hora',
      zero: '0 horas',
    );
    String _temp2 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutesString minutos',
      one: '1 minuto',
      zero: '0 minutos',
    );
    return '$_temp0, $_temp1 e $_temp2';
  }

  @override
  String get timeWithoutVape => 'Tempo sem vape';

  @override
  String startDateLabel(String date) {
    return 'Início: $date';
  }

  @override
  String scheduledStart(String date) {
    return 'Seu início está marcado para $date.';
  }

  @override
  String get estimatedAvoided => 'Valor estimado não gasto';

  @override
  String get moneyExplanation => 'Estimativa pelo gasto médio informado e pelos períodos sem uso registrados. Não representa economia comprovada.';

  @override
  String nextQuitMilestone(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$daysString dias',
      one: '1 dia',
    );
    return 'Próxima conquista: $_temp0';
  }

  @override
  String get allMilestones => 'Você alcançou os marcos iniciais. Continue no seu ritmo.';

  @override
  String get relapseTitle => 'Registrar uso de vape?';

  @override
  String get relapseBody => 'Isso não apaga o progresso que você já fez. Vamos registrar 1 puff e começar uma nova sequência agora, mantendo a anterior.';

  @override
  String get relapseConfirm => 'Registrar e recomeçar';

  @override
  String get cancelButton => 'Cancelar';

  @override
  String get beforeStartUse => 'O uso será registrado sem alterar sua data de início.';

  @override
  String get lastSevenDays => 'Últimos 7 dias';

  @override
  String get noRecord => 'Sem informação';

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
    return '$_temp0 · meta $targetString';
  }

  @override
  String get dayInProgress => 'Em andamento';

  @override
  String get withinTarget => 'Dentro da meta';

  @override
  String get aboveTarget => 'Acima da meta';

  @override
  String get noCompletedDays => 'A evolução aparecerá após o primeiro dia encerrado com registros.';

  @override
  String evolutionLess(String percent) {
    return 'Média registrada: $percent% abaixo da estimativa inicial.';
  }

  @override
  String evolutionMore(String percent) {
    return 'Média registrada: $percent% acima da estimativa inicial.';
  }

  @override
  String get historyHint => 'Dias sem informação não contam como dias sem consumo. Uma pausa não apaga suas conquistas.';

  @override
  String get totalQuitTime => 'Tempo acumulado sem vape';

  @override
  String get longestQuitTime => 'Maior sequência';

  @override
  String journeyStart(String date) {
    return 'Início da jornada: $date';
  }

  @override
  String get sessionHistory => 'Histórico de sequências';

  @override
  String get activeSession => 'Sequência atual';

  @override
  String sessionPeriod(String start, String end) {
    return '$start até $end';
  }

  @override
  String get achievementsTitle => 'Conquistas pessoais';

  @override
  String get noAchievements => 'Suas conquistas aparecerão aqui, um passo de cada vez.';

  @override
  String get firstRecordAward => 'Primeiro registro';

  @override
  String get firstDayAward => 'Primeiro dia dentro da meta';

  @override
  String get threeDaysAward => '3 dias de consistência';

  @override
  String get sevenDaysAward => '7 dias de consistência';

  @override
  String get firstCravingAward => 'Primeira vontade atravessada';

  @override
  String get tenCravingsAward => '10 vontades atravessadas';

  @override
  String quitDaysAward(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$daysString dias sem vape',
      one: '1 dia sem vape',
    );
    return '$_temp0';
  }

  @override
  String get cravingHeading => 'Segura só um pouco.';

  @override
  String get cravingBody => 'Segura só mais um pouco. Siga seu ritmo.';

  @override
  String get breatheIn => 'Inspire suavemente';

  @override
  String get breatheOut => 'Solte o ar devagar';

  @override
  String get breatheOwnPace => 'Respire como for confortável. Ou só acompanhe o tempo.';

  @override
  String secondsRemaining(int seconds) {
    final intl.NumberFormat secondsNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String secondsString = secondsNumberFormat.format(seconds);

    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$secondsString segundos',
      one: '1 segundo',
      zero: '0 segundos',
    );
    return '$_temp0';
  }

  @override
  String get cravingReady => 'A pausa terminou. Como foi para você?';

  @override
  String get cravingDone => 'Consegui passar por essa vontade';

  @override
  String get cravingFeedback => 'Você deu espaço a essa pausa. Um passo de cada vez.';

  @override
  String get leavePause => 'Voltar sem registrar';

  @override
  String get profileLocal => 'Escolha nas Configurações se quer sincronizar sua jornada entre aparelhos.';

  @override
  String get notificationsNotEnabled => 'Notificações não ativadas. Nenhuma permissão foi solicitada.';

  @override
  String profileGoal(String goal) {
    return 'Objetivo: $goal';
  }

  @override
  String dailyAverageSpend(String amount) {
    return 'Gasto médio estimado: $amount/dia';
  }

  @override
  String get optionalSpend => 'Gasto e frequência · opcional';

  @override
  String get paywallTitle => 'Continue sua jornada';

  @override
  String get paywallSubtitle => 'Tenha o DesVape ao seu lado enquanto você reduz ou deixa o vape.';

  @override
  String get paywallProgress => 'Acompanhe seu progresso';

  @override
  String get paywallCraving => 'Supere momentos de vontade';

  @override
  String get paywallGoals => 'Metas e conquistas';

  @override
  String get paywallHistory => 'Veja sua evolução ao longo do tempo';

  @override
  String trialPreview(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$daysString dias grátis',
      one: '1 dia grátis',
    );
    return '$_temp0';
  }

  @override
  String get monthlyPlan => 'Mensal';

  @override
  String get fullExperience => 'A experiência completa';

  @override
  String get pricePending => 'Preço ainda não definido';

  @override
  String get billingPreviewNotice => 'Prévia de assinatura. Nenhuma compra ou trial será iniciado nesta versão.';

  @override
  String get billingTermsPreview => 'Após o período grátis, a assinatura será renovada automaticamente. Cancele quando quiser.';

  @override
  String get trialUnavailable => 'Trial disponível em breve';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get restoreUnavailable => 'A restauração estará disponível quando as compras forem integradas.';

  @override
  String get restoreNoAccess => 'Nenhuma assinatura ativa foi encontrada.';

  @override
  String get developmentContinue => 'Testar o app · modo desenvolvimento';

  @override
  String get developmentAccessHint => 'Acesso temporário para testar. Não é trial nem assinatura.';

  @override
  String get backToApp => 'Voltar ao app';

  @override
  String get accountPreferences => 'Conta e preferências';

  @override
  String get subscriptionInactive => 'Assinatura não ativada';

  @override
  String get subscriptionTrial => 'Trial ativo';

  @override
  String get subscriptionActive => 'Assinatura ativa';

  @override
  String get subscriptionExpired => 'Assinatura expirada';

  @override
  String get subscriptionPreview => 'Acesso de desenvolvimento';

  @override
  String get subscriptionLoadFailed => 'Não foi possível verificar seu acesso. Tente novamente.';

  @override
  String get subscriptionRetry => 'Verificar acesso';

  @override
  String get paywallStartingPoint => 'Seu ponto de partida';

  @override
  String get blockTapHint => 'Toque na peça e depois no espaço. Toque na peça encaixada para retirá-la.';

  @override
  String get blockOccupied => 'Ocupado';

  @override
  String get blockEmpty => 'Livre';

  @override
  String get urgeYes => 'Sim, passou';

  @override
  String get urgeNotYet => 'Ainda não';

  @override
  String get myReasons => 'Meus motivos';

  @override
  String get rememberReasons => 'O que fez você começar? Reserve um momento para lembrar por que essa mudança importa para você.';

  @override
  String trialFullAccess(int days) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$daysString dias grátis para usar o DesVape completo.',
      one: '1 dia grátis para usar o DesVape completo.',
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
      other: 'Começar $daysString dias grátis',
      one: 'Começar 1 dia grátis',
    );
    return '$_temp0';
  }

  @override
  String get bestChoice => 'Melhor escolha';

  @override
  String get billingPreviewBadge => 'Prévia · sem cobrança';

  @override
  String get quarterlyPlan => 'Trimestral';

  @override
  String get blockRemove => 'Retirar peça';

  @override
  String get blockOutside => 'Fora da forma';

  @override
  String get activityHubTitle => 'Ocupar minha cabeça';

  @override
  String get activityHubSubtitle => 'Atividades rápidas para mudar o foco por alguns minutos.';

  @override
  String get activityShortSession => 'Uma partida curta';

  @override
  String get activityDuration => 'Aproximadamente 2–4 minutos';

  @override
  String get activityContinue => 'Continuar jogando';

  @override
  String get pathsTitle => 'Caminhos';

  @override
  String get pathsDescription => 'Gire as peças e ligue a entrada à saída.';

  @override
  String get shapesTitle => 'Formas';

  @override
  String get shapesDescription => 'Encaixe todas as peças na silhueta.';

  @override
  String get gardenTitle => 'Jardim de Pares';

  @override
  String get gardenDescription => 'Encontre os pares e exercite a memória.';

  @override
  String get detailsTitle => 'Detalhes';

  @override
  String get detailsDescription => 'Encontre objetos escondidos na cena.';

  @override
  String get activityUndo => 'Desfazer';

  @override
  String get activityReset => 'Recomeçar';

  @override
  String get activityHint => 'Dica';

  @override
  String get activitySkip => 'Pular fase';

  @override
  String get activityEntry => 'Entrada';

  @override
  String get activityExit => 'Saída';

  @override
  String activityPhase(int current) {
    final intl.NumberFormat currentNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);

    return 'Fase $currentString';
  }

  @override
  String pathCell(int row, int column) {
    final intl.NumberFormat rowNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String rowString = rowNumberFormat.format(row);
    final intl.NumberFormat columnNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String columnString = columnNumberFormat.format(column);

    return 'Peça na linha $rowString, coluna $columnString. Toque para girar.';
  }

  @override
  String gardenPairs(int found, int total) {
    final intl.NumberFormat foundNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String foundString = foundNumberFormat.format(found);
    final intl.NumberFormat totalNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$foundString de $totalString pares encontrados';
  }

  @override
  String get activityRetry => 'Tentar novamente';

  @override
  String get activitySaveError => 'Não foi possível salvar agora. Seu progresso nesta tela foi mantido.';

  @override
  String get activityAssetError => 'Não foi possível abrir a cena.';

  @override
  String get activityLevels => 'Fases';

  @override
  String get activitySkipped => 'Outro desafio, no seu ritmo.';

  @override
  String get activityComplete => 'Fase concluída';

  @override
  String get activityNext => 'Próxima fase';

  @override
  String get activityFinishSession => 'Encerrar por aqui';

  @override
  String get activityCheckIn => 'Como está a vontade agora?';

  @override
  String get activityPassed => 'Passou';

  @override
  String get activityReduced => 'Diminuiu';

  @override
  String get activityStrong => 'Ainda está forte';

  @override
  String get activityOneMore => 'Continuar por mais uma fase';

  @override
  String get activityOtherGame => 'Outro jogo';

  @override
  String get detailsSceneLabel => 'Cena ilustrada para explorar. Amplie para procurar os objetos.';

  @override
  String get detailsZoom => 'Amplie com dois dedos e explore a cena.';

  @override
  String get objectKey => 'Chave';

  @override
  String get objectBlueCup => 'Xícara azul';

  @override
  String get objectScissors => 'Tesoura';

  @override
  String get objectWateringCan => 'Regador';

  @override
  String get objectButterfly => 'Borboleta';

  @override
  String get objectApple => 'Maçã';

  @override
  String get objectBird => 'Pássaro';

  @override
  String get objectBook => 'Livro';

  @override
  String get objectOchreBook => 'Livro amarelo fechado';

  @override
  String get objectWhiteCup => 'Xícara branca';

  @override
  String get objectShell => 'Concha';

  @override
  String get couldNotOpenThePage => 'Não foi possível abrir a página. Verifique sua conexão e tente novamente.';

  @override
  String get finishSigningInInYour => 'Conclua o acesso no navegador. Se fechou ou cancelou, volte às opções abaixo.';

  @override
  String get youCanceledSignInYou => 'Você cancelou o acesso. Pode tentar novamente quando quiser.';

  @override
  String get couldNotOpenTheBrowser => 'Não foi possível abrir o navegador. Tente novamente ou use e-mail.';

  @override
  String get thisSignInMethodIs => 'Este método ainda não está configurado nesta versão. Continue com e-mail.';

  @override
  String get couldNotStartSignIn => 'Não foi possível iniciar o acesso. Tente novamente ou use e-mail.';

  @override
  String get couldNotVerifyTheSign => 'Não foi possível validar o retorno do login. Tente entrar novamente.';

  @override
  String get backToSignInOptions => 'Voltar às opções de acesso';

  @override
  String get continueWithEmail => 'Continuar com e-mail';

  @override
  String get alreadyHaveAnAccountSign => 'Já tem uma conta? Entrar';

  @override
  String get continueWithoutAnAccountDevelopment => 'Continuar sem conta • desenvolvimento';

  @override
  String get cancelPasswordRecovery => 'Cancelar recuperação';

  @override
  String get deleteAccount => 'Excluir conta';

  @override
  String get yourAccountProfilePhotoAnd => 'Sua conta, perfil, foto e jornada sincronizada serão excluídos. A jornada, motivos e registros desta conta neste aparelho serão apagados. Isso não pode ser desfeito. Dados locais em outros aparelhos precisam ser apagados lá.';

  @override
  String get deletingYourAccountDoesNot => 'Excluir a conta não cancela uma assinatura da loja. Cancele-a nos ajustes de assinaturas antes de continuar.';

  @override
  String get iUnderstandAndWantTo => 'Entendo e quero excluir permanentemente';

  @override
  String get deleting => 'Excluindo…';

  @override
  String get finishCleanupOnThisDevice => 'Concluir limpeza neste aparelho';

  @override
  String get deletePermanently => 'Excluir permanentemente';

  @override
  String get yourAccountWasDeletedFrom => 'Sua conta foi excluída no servidor, mas falta concluir a limpeza deste aparelho ou encerrar a sessão. Toque em concluir para tentar novamente.';

  @override
  String get deletingAnAppleLinkedAccount => 'A exclusão de contas Apple ainda depende da revogação da autorização no servidor. Nada foi excluído por esta solicitação.';

  @override
  String get deletionDidNotFinishYour => 'A exclusão não foi concluída. Sua foto pode já ter sido removida, mas a conta e os registros locais foram preservados. Tente novamente.';

  @override
  String get couldNotConfirmDeletionWith => 'Não foi possível confirmar a exclusão com esta sessão. Seus dados locais não foram apagados. Entre novamente ou procure o suporte.';

  @override
  String get couldNotConfirmDeletionYour => 'Não foi possível confirmar a exclusão. Seus dados locais foram preservados. Verifique sua conexão e tente novamente.';

  @override
  String get continueWithApple => 'Continuar com Apple';

  @override
  String get continueWithGoogle => 'Continuar com Google';

  @override
  String get togetherAtOurOwnPace => 'Juntos, cada um no seu ritmo.';

  @override
  String get beTheFirstToJoin => 'Seja a primeira pessoa a participar.';

  @override
  String get confirmYourParticipation => 'Confirme sua participação';

  @override
  String get joinIfYouWant => 'Participe se quiser';

  @override
  String get yourProfileWillReappearAfter => 'Seu perfil volta a aparecer após o aceite. Sua identificação e foto compartilhada serão mantidas.';

  @override
  String get otherParticipantsWillSeeYour => 'Outros participantes verão seu pinguim, posição, XP semanal e geral e a identificação que você escolher.';

  @override
  String get eachCoinEarnedFromActivities => 'Cada moeda ganha em atividades vale 1 XP. Compras não reduzem o XP. Consumo, abstinência e outros registros da jornada ficam privados.';

  @override
  String get useMyDisplayName => 'Usar meu nome de exibição';

  @override
  String get whenThisIsOffYou => 'Se desativado, você aparece como Pinguim e um código. Alterações no seu nome passam pelo filtro antes de aparecer.';

  @override
  String get showMyPhoto => 'Mostrar minha foto';

  @override
  String get sendsACopyOfThis => 'Envia uma cópia desta foto para revisão. Se aprovada, fica visível até você sair.';

  @override
  String get yourAvatarWillBeThe => 'Seu avatar será o pinguim.';

  @override
  String get iAmOrOlder => 'Tenho 18 anos ou mais.';

  @override
  String get iAgreeToShareThis => 'Concordo em compartilhar esses dados com a comunidade.';

  @override
  String communityRulesVersionArg(Object arg1) {
    return 'Regras da comunidade · versão $arg1';
  }

  @override
  String get onlyUseANameAnd => 'Use apenas nome e foto que você tenha direito de compartilhar. Respeite as outras pessoas. Não publique conteúdo ofensivo, discriminatório, sexual, violento ou ilegal, não divulgue dados de terceiros, não se passe por outra pessoa e não manipule o ranking. Fotos passam por revisão. Você pode denunciar ou bloquear perfis. A moderação pode remover fotos ou suspender a participação.';

  @override
  String get iHaveReadAndAccept => 'Li e aceito as regras da comunidade.';

  @override
  String get confirming => 'Confirmando…';

  @override
  String get confirmParticipation => 'Confirmar participação';

  @override
  String get joinTheCommunity => 'Participar da comunidade';

  @override
  String get leaveTheCommunity => 'Sair da comunidade';

  @override
  String get youCanLeaveAtAny => 'Você pode sair a qualquer momento. Seu perfil deixará de aparecer e suas moedas serão preservadas.';

  @override
  String get signInToJoinThe => 'Entre na sua conta para participar da comunidade.';

  @override
  String get yourSessionHasExpiredSign => 'Sua sessão expirou. Entre novamente.';

  @override
  String get tooManyAttemptsWaitA => 'Muitas tentativas. Aguarde um pouco e tente novamente.';

  @override
  String get thisProfileIsNoLonger => 'Este perfil não está mais disponível.';

  @override
  String get participationSuspended => 'Participação suspensa.';

  @override
  String get acceptTheRulesToJoin => 'Aceite as regras para participar da comunidade.';

  @override
  String get updateTheAppToRead => 'Atualize o aplicativo para ler e aceitar as regras atuais.';

  @override
  String get yourDisplayNameCannotBe => 'O nome do seu perfil não está disponível para uso na comunidade. Escolha a identificação gerada ou ajuste o nome no Perfil.';

  @override
  String get theCommunityIsCurrentlyUnavailable => 'A comunidade está indisponível no momento.';

  @override
  String get leaveTheCommunity75 => 'Sair da comunidade?';

  @override
  String get yourProfileWillBeRemoved => 'Seu perfil sai do ranking e a foto compartilhada é apagada. Suas moedas e seu XP continuam com você.';

  @override
  String get leave => 'Sair';

  @override
  String couldNotConfirmThatYou(Object arg1) {
    return 'Saída não confirmada. $arg1';
  }

  @override
  String get yourParticipationWasSuspendedBy => 'Participação suspensa pela moderação.';

  @override
  String get youAreNotAMember => 'Você não participa da comunidade.';

  @override
  String get weekly82 => 'Semanal';

  @override
  String get allTime => 'Geral';

  @override
  String get rankings => 'Ranking';

  @override
  String get youGotHereFirstNew => 'Você chegou primeiro. Novos participantes aparecerão aqui.';

  @override
  String get showMore => 'Ver mais';

  @override
  String get yourRank => 'Sua posição';

  @override
  String get resetsOnMondayAtUtc => 'Reinicia na segunda-feira, às 00h UTC.';

  @override
  String get allXpEarnedSoFar => 'Todo o XP acumulado. Compras não descontam XP.';

  @override
  String get blockParticipant => 'Bloquear participante?';

  @override
  String get neitherOfYouWillSee => 'Vocês deixarão de ver os perfis um do outro e de aparecer nos respectivos rankings.';

  @override
  String get block => 'Bloquear';

  @override
  String get participantBlocked => 'Participante bloqueado.';

  @override
  String get reportSentForReview => 'Denúncia enviada para análise.';

  @override
  String get backToTheCommunity => 'Voltar à comunidade';

  @override
  String get publicProfile => 'Perfil público';

  @override
  String get reportParticipant => 'Denunciar participante';

  @override
  String get impersonation => 'Identidade falsa';

  @override
  String get inappropriateName => 'Nome inadequado';

  @override
  String get inappropriatePhoto => 'Foto inadequada';

  @override
  String get possiblyUnderage => 'Possível menor de idade';

  @override
  String get spamOrAbuse => 'Spam ou abuso';

  @override
  String get report => 'Denunciar';

  @override
  String get participantSPhoto => 'Foto do participante';

  @override
  String get communityMember => 'Membro da comunidade';

  @override
  String get penguinCompanion => 'Pinguim companheiro';

  @override
  String get loadingProfile => 'Carregando perfil';

  @override
  String get weeklyXp => 'XP semanal';

  @override
  String get totalXp => 'XP total';

  @override
  String get thisWeek => 'Na semana';

  @override
  String get allTime112 => 'No geral';

  @override
  String get equippedItem => 'Peça equipada';

  @override
  String get equippedItems => 'Peças equipadas';

  @override
  String get yourBreaksAndTriggers => 'Suas pausas e gatilhos';

  @override
  String get yourTriggersLastDays => 'Seus gatilhos • últimos 7 dias';

  @override
  String outOfArgEntriesWith(Object arg1) {
    return 'Dos $arg1 registros com gatilho informado.';
  }

  @override
  String argWasYourMostFrequent(Object arg1) {
    return '$arg1 foi seu gatilho mais frequente nos últimos 7 dias.';
  }

  @override
  String yourCravingEasedInArg(Object arg1, Object arg2) {
    return 'Em $arg1 das últimas $arg2 pausas, a vontade diminuiu.';
  }

  @override
  String get breaksWithBeforeAndAfter => 'Pausas com respostas antes e depois, nos últimos 30 dias.';

  @override
  String get mild => 'Leve';

  @override
  String get moderate => 'Média';

  @override
  String get strong => 'Forte';

  @override
  String get boredom => 'Tédio';

  @override
  String get anxiety => 'Ansiedade';

  @override
  String get stress => 'Estresse';

  @override
  String get afterEating => 'Depois de comer';

  @override
  String get withFriends => 'Com amigos';

  @override
  String get workOrStudy => 'Trabalho/estudo';

  @override
  String get habit => 'Hábito automático';

  @override
  String get other => 'Outro';

  @override
  String get skip => 'Pular';

  @override
  String get yourPuffWasLoggedCould => 'O puff foi salvo. Não foi possível guardar o gatilho.';

  @override
  String get yourPuffIsSavedTry => 'O puff está salvo. Tente o gatilho novamente ou pule.';

  @override
  String get whatTriggeredItThisTime => 'O que mais pesou agora?';

  @override
  String get yourCravingEased => 'Sua vontade diminuiu.';

  @override
  String get couldNotSaveTryAgain => 'Não foi possível salvar. Tente novamente.';

  @override
  String get howDoYouFeelNow => 'E agora?';

  @override
  String get breakComplete => 'Pausa concluída';

  @override
  String get trySavingTheBreakAgain => 'Tentar salvar pausa novamente';

  @override
  String balanceArgCoinsPlusArg(Object arg1, Object arg2) {
    return 'Saldo de $arg1 moedas. Mais $arg2 moedas.';
  }

  @override
  String balanceArgCoins(Object arg1) {
    return 'Saldo de $arg1 moedas';
  }

  @override
  String get customizeYourPenguin => 'Personalizar pinguim';

  @override
  String get dailyMissions => 'Missões diárias';

  @override
  String get loadingMissions => 'Carregando missões';

  @override
  String get refreshMissions => 'Atualizar missões';

  @override
  String get solveAPuzzle => 'Resolver um puzzle';

  @override
  String get completeABreak => 'Completar uma pausa';

  @override
  String get doBothActivities => 'Fazer as duas atividades';

  @override
  String get showingTheLastConfirmedProgress => 'Exibindo o último progresso confirmado.';

  @override
  String get complete => 'Concluída';

  @override
  String get myPenguin => 'Meu pinguim';

  @override
  String get signInToOpenThe => 'Entre na sua conta para acessar a loja e o guarda-roupa.';

  @override
  String get head => 'Cabeça';

  @override
  String get face => 'Rosto';

  @override
  String get neck => 'Pescoço';

  @override
  String get beard => 'Barba';

  @override
  String buyArg(Object arg1) {
    return 'Comprar $arg1?';
  }

  @override
  String thisCostsArgCoinsThe(Object arg1) {
    return 'Serão usadas $arg1 moedas. A peça ficará no seu guarda-roupa.';
  }

  @override
  String get confirmPurchase => 'Confirmar compra';

  @override
  String get itemAddedToYourWardrobe => 'Peça adicionada ao guarda-roupa.';

  @override
  String get couldNotFinishRefreshBefore => 'Não foi possível concluir. Atualize antes de tentar de novo.';

  @override
  String get itemRemoved => 'Peça removida.';

  @override
  String get itemEquipped => 'Peça equipada.';

  @override
  String get shop => 'Loja';

  @override
  String get wardrobe => 'Guarda-roupa';

  @override
  String get refreshingAccessories => 'Atualizando acessórios';

  @override
  String get sessionUnavailableCheckThatYou => 'Sessão indisponível. Confira se sua conta está conectada.';

  @override
  String get connectionUnavailableRefreshToBuy => 'Conexão indisponível. Atualize para comprar ou equipar.';

  @override
  String get couldNotRefreshYourItems => 'Não foi possível atualizar suas peças.';

  @override
  String get theShopHasNoAccessories => 'A loja ainda está sem acessórios.';

  @override
  String get yourWardrobeIsEmptyTry => 'Seu guarda-roupa está vazio. Experimente uma peça na loja.';

  @override
  String get youDoNotHaveEnough => 'Saldo insuficiente para esta peça.';

  @override
  String get thePriceChangedCheckThe => 'O preço mudou. Confira o valor atualizado.';

  @override
  String get thisItemIsNoLonger => 'Esta peça saiu da loja.';

  @override
  String get thisItemIsAlreadyIn => 'Esta peça já está no seu guarda-roupa.';

  @override
  String get yourPenguinIsAlreadyWearing => 'Seu pinguim já está com essa combinação.';

  @override
  String get yourSessionChangedCheckYour => 'Sua sessão mudou. Confira sua conta.';

  @override
  String get noConnectionToConfirmRefresh => 'Sem conexão para confirmar. Atualize para verificar.';

  @override
  String get couldNotFinishRefreshAnd => 'Não foi possível concluir. Atualize e tente novamente.';

  @override
  String get balanceUnavailable => 'Saldo indisponível';

  @override
  String get tapAnItemToTry => 'Toque em uma peça para experimentar';

  @override
  String get equipped => 'Equipado';

  @override
  String get updateTheApp => 'Atualize o aplicativo';

  @override
  String get inWardrobe => 'No guarda-roupa';

  @override
  String get coinShort => 'Falta 1 moeda';

  @override
  String argCoinsShort(Object arg1) {
    return 'Faltam $arg1 moedas';
  }

  @override
  String get remove => 'Remover';

  @override
  String get equip => 'Equipar';

  @override
  String get buy => 'Comprar';

  @override
  String get closeSelection => 'Fechar seleção';

  @override
  String get owned => 'Adquirido';

  @override
  String get refresh => 'Atualizar';

  @override
  String get syncingYourJourney => 'Sincronizando jornada…';

  @override
  String get syncNow => 'Sincronizar agora';

  @override
  String get restoreAndSyncYourJourney => 'Restaurar e sincronizar jornada';

  @override
  String get turnOnJourneySync => 'Ativar sincronização da jornada';

  @override
  String get syncYourJourney => 'Sincronizar sua jornada?';

  @override
  String get yourSupabaseAccountWillStore => 'Sua conta no Supabase guardará metas, estimativas de gasto, consumo e horários, abstinência, atividades e resultados, aparência, avatar e som. Motivos, gatilhos e intensidades ficam neste aparelho.\n\nRegistros de aparelhos diferentes serão somados. Vale a primeira meta salva na conta. Ao pausar, os dados já enviados continuam na conta e as mudanças locais aguardam a retomada.';

  @override
  String get turnOn => 'Ativar';

  @override
  String get syncPendingYourLocalData => 'Sincronização pendente. Seus dados locais estão disponíveis. Vamos tentar de novo.';

  @override
  String get couldNotTurnOnSync => 'Não foi possível ativar a sincronização. Tente novamente.';

  @override
  String get noJourneyWasFoundYou => 'Nenhuma jornada encontrada. Você pode começar abaixo.';

  @override
  String get journeySynced => 'Jornada sincronizada.';

  @override
  String get pauseOnThisDevice => 'Pausar neste aparelho';

  @override
  String get puzzle => 'Puzzle';

  @override
  String get breathing => 'Respiração';

  @override
  String get duringTheGuidedBreakThe => 'Na pausa guiada, o círculo ajuda a acompanhar a respiração. Experimente no seu ritmo.';

  @override
  String get atYourOwnPace => 'No seu ritmo';

  @override
  String get wellDone => 'Muito bem';

  @override
  String get breatheIn240 => 'Inspire';

  @override
  String get breatheOut241 => 'Solte o ar';

  @override
  String get replayPreview => 'Repetir prévia';

  @override
  String get pathCompleteInYourJourney => 'Caminho completo! Na jornada, você pode seguir para outro desafio quando quiser.';

  @override
  String get turnTheMiddlePieceTo => 'Gire a peça do meio para ligar as setas. Na jornada, há sempre uma nova fase, sem limite de tempo.';

  @override
  String get optionalPreviewItDoesNot => 'Prévia opcional. Não registra atividade nem dá moedas.';

  @override
  String solvingAPuzzleEarnsArg(Object arg1) {
    return 'Resolver um puzzle vale $arg1 moedas na missão do dia.';
  }

  @override
  String get solvePuzzlesAndTakeBreaks => 'Resolva puzzles e faça pausas para ganhar moedas e trocar por acessórios.';

  @override
  String get feelFreeToTryThings => 'Você pode experimentar à vontade nesta prévia.';

  @override
  String get yourDailyTarget => 'Sua meta diária';

  @override
  String get yourVapeFreeTime => 'Seu tempo sem vape';

  @override
  String aimForArgFewerPuffs(Object arg1) {
    return 'Meta de $arg1 a menos por dia.';
  }

  @override
  String get adjustThePuffLimitBelow => 'Ajuste o limite de puffs abaixo.';

  @override
  String get whenYouFinish => 'Ao concluir';

  @override
  String get yourTimerStartsWhenYou => 'Seu contador começa ao concluir a configuração. Seu histórico fica salvo, mesmo se você recomeçar.';

  @override
  String get noticingWhenYouVapeIs => 'Perceber quando você usa o vape é um passo para retomar suas escolhas.';

  @override
  String get ifYouWantToTrack => 'Se quiser acompanhar seus gastos, volte à etapa de consumo e informe o valor de uma compra.';

  @override
  String get seeHowMuchVapingCosts => 'Veja quanto o vape representa no seu orçamento a cada mês.';

  @override
  String get whenACravingHitsThink => 'Quando bater a vontade, lembre de quem você quer ter por perto.';

  @override
  String get setAsideAMomentIn => 'Reserve um momento do seu dia para cuidar de você.';

  @override
  String get useTodaySEstimateAs => 'Use a estimativa de hoje como referência para acompanhar seu progresso.';

  @override
  String get logWhenYouVapeTo => 'Registre quando usar o vape para perceber em quais momentos ele entra na rotina.';

  @override
  String get trackYourEstimatedSpendingIn => 'Acompanhe a estimativa de gastos na aba Progresso.';

  @override
  String get useYourEntriesToSee => 'Use seus registros para perceber como o consumo muda ao longo do tempo.';

  @override
  String get spendYourBreakDoingSomething => 'Passe a pausa fazendo algo com alguém que você quer ter por perto.';

  @override
  String get takeABreakDuringThe => 'Separe uma pausa do dia para observar como você se sente.';

  @override
  String get useYourEntriesToFollow => 'Use seus registros para acompanhar pequenas mudanças ao longo dos dias.';

  @override
  String get takeItOneStepAt => 'Um passo de cada vez para reduzir ou deixar o vape, com apoio nos momentos de vontade.';

  @override
  String get letSAdjustYourTracking => 'Vamos ajustar o acompanhamento ao que você quer fazer agora.';

  @override
  String get aPenguinOfYourOwn => 'Um pinguim pra chamar de seu';

  @override
  String get tryAccessoriesOnYourJourney => 'Experimente os acessórios do seu companheiro de jornada.';

  @override
  String argThisHelpsSetYour(Object arg1) {
    return '$arg1 Isso ajuda a definir seu ponto de partida.';
  }

  @override
  String get whatMotivatesYouMost => 'O que mais te motiva?';

  @override
  String get chooseTheReasonYouWant => 'Escolha o motivo que você quer levar para o seu plano.';

  @override
  String get havingMoreFreedom => 'Ter mais liberdade';

  @override
  String get takingCareOfMyWell => 'Cuidar do meu bem-estar';

  @override
  String get spendingLess => 'Gastar menos';

  @override
  String get beingThereForThePeople => 'Estar presente para quem amo';

  @override
  String get optionalYourAnswerStaysOn => 'Resposta opcional, guardada neste aparelho até você concluir.';

  @override
  String get whatHelpsWhenACraving => 'O que ajuda na hora da vontade?';

  @override
  String get tryBothOptionsAndLeave => 'Experimente as duas opções e deixe aberta a que quer tentar primeiro.';

  @override
  String yourCurrentEstimatedSpendingOver(Object arg1) {
    return 'Seu gasto atual estimado em 30 dias é de $arg1.';
  }

  @override
  String get yourPlanToCutDown => 'Seu plano para reduzir';

  @override
  String get yourPlanToQuitVaping => 'Seu plano para deixar o vape';

  @override
  String argPuffsPerDay(Object arg1) {
    return '$arg1 puffs por dia';
  }

  @override
  String get timerStartsToday => 'Contador a partir de hoje';

  @override
  String get logPuffsInTodayAnd => 'Registre em Hoje e acompanhe o consumo em relação à sua meta.';

  @override
  String get trackYourVapeFreeTime => 'Acompanhe seu tempo sem vape e seus registros na aba Progresso.';

  @override
  String get optionalCommunity => 'Comunidade opcional';

  @override
  String get xpRankingsForPeopleAged => 'Ranking de XP para maiores de 18 anos. Você escolhe participar e pode usar um nome neutro. Seus registros ficam privados.';

  @override
  String stepArgOfArg(Object arg1, Object arg2) {
    return 'Etapa $arg1 de $arg2';
  }

  @override
  String get couldNotSaveThisStep => 'Não foi possível guardar esta etapa no aparelho.';

  @override
  String get checkPricesAndTermsBefore => 'Confira os valores e as condições antes de decidir. Salvar o plano não gera cobrança.';

  @override
  String get saveMyPlanAndSee => 'Salvar meu plano e ver assinatura';

  @override
  String get skipQuestion => 'Pular pergunta';

  @override
  String get breathingForYourFirstBreak => 'Respiração para a primeira pausa';

  @override
  String get pathsForYourFirstBreak => 'Caminhos para a primeira pausa';

  @override
  String get openTheGuidedBreakIn => 'Abra a pausa guiada em Hoje. Se preferir mudar de foco, os puzzles ficam no mesmo lugar.';

  @override
  String get openPathsInTodayYou => 'Abra Caminhos em Hoje. Você pode jogar novos desafios quando quiser.';

  @override
  String get missionsThatEarnAccessories => 'Missões que viram acessórios';

  @override
  String get earnCoinsFromPuzzlesAnd => 'Ganhe moedas com puzzles e pausas. Escolha novas peças para o seu pinguim.';

  @override
  String get fullAccess => 'Acesso completo';

  @override
  String get planCurrentlyUnavailable => 'Plano indisponível no momento';

  @override
  String get theStoreHasNotConfirmed => 'A loja ainda não confirmou acesso ativo. Aguarde a confirmação ou tente restaurar suas compras.';

  @override
  String get purchaseCanceledNothingChanged => 'Compra cancelada. Nenhuma alteração foi feita.';

  @override
  String get couldNotCompleteThePurchase => 'Não foi possível concluir a compra. Tente novamente.';

  @override
  String startArg(Object arg1) {
    return 'Começar $arg1';
  }

  @override
  String get subscribe => 'Assinar';

  @override
  String get subscriptionsUnavailable => 'Assinaturas indisponíveis';

  @override
  String get yourSubscriptionRenewsAutomaticallyCancel => 'A assinatura será renovada automaticamente. Cancele quando quiser nos ajustes da loja.';

  @override
  String get privacy => 'Privacidade';

  @override
  String get termsOfUse => 'Termos de uso';

  @override
  String get couldNotLoadPlansTry => 'Não foi possível carregar os planos. Tentar novamente';

  @override
  String get settings => 'Configurações';

  @override
  String get shopAndWardrobe => 'Loja e guarda-roupa';

  @override
  String get myJourney => 'Minha jornada';

  @override
  String get monthlyRecaps => 'Retrospectivas';

  @override
  String get yourMonthOneStepAt => 'Seu mês, um passo de cada vez';

  @override
  String get yourHabitsDays => 'SEU RITMO · 7 DIAS';

  @override
  String get howWeCalculateYourHabits => 'Como seu ritmo é calculado';

  @override
  String get aLookAtYourJourney => 'Uma leitura da sua jornada';

  @override
  String get weUseTheLastFull => 'Usamos os últimos 7 dias completos, sem incluir hoje. No modo reduzir, 70% considera o avanço da estimativa inicial até a meta do dia; 30%, os dias dentro da meta. No modo parar, 70% considera o tempo registrado sem vape; 30%, os dias completos da sequência.\n\nSão necessários 3 dias com dados. Dias desconhecidos não viram zero. As fases refletem o ritmo recente e podem mudar; não apagam conquistas. Não é uma avaliação de saúde.';

  @override
  String get gotIt => 'Entendi';

  @override
  String get eachDayHelpsRevealYour => 'Cada dia ajuda a revelar seu ritmo.';

  @override
  String get oneStepAtATime => 'Um passo de cada vez. Continue no seu ritmo.';

  @override
  String get yourJourneyContinuesOneDay => 'Seu caminho continua. Um dia de cada vez.';

  @override
  String recentHabitsArg(Object arg1) {
    return 'Ritmo recente: $arg1';
  }

  @override
  String get waitingForThreeFullDays => 'Aguardando três dias completos com dados';

  @override
  String argOfDaysWithData(Object arg1, Object arg2) {
    return '$arg1 de 7 dias com dados$arg2';
  }

  @override
  String argOfDaysToReveal(Object arg1) {
    return '$arg1 de 3 dias para revelar seu ritmo';
  }

  @override
  String get waitAMomentAndTry => 'Aguarde um instante e tente novamente.';

  @override
  String get logged => 'Registrado';

  @override
  String get couldNotLogThisEntry => 'Não foi possível registrar. Tente novamente.';

  @override
  String get logPuff => 'Registrar puff';

  @override
  String get logAPuffNow => 'Registrar um puff agora?';

  @override
  String get thisEntryWillBeAdded => 'O registro entra na sua jornada de hoje.';

  @override
  String get yourMonthIsUnderway => 'Seu mês está acontecendo';

  @override
  String get yourFirstRecapAppearsAt => 'Sua primeira retrospectiva aparece quando um mês com registros terminar.';

  @override
  String get reviewMyMonth => 'Rever meu mês';

  @override
  String yourArgOnDesvape(Object arg1) {
    return 'Seu $arg1 no DesVape';
  }

  @override
  String get oneStepAtATime375 => 'Um passo\nde cada vez';

  @override
  String get aStoryToldThroughYour => 'Uma história feita com seus registros.';

  @override
  String get puffsLogged => 'Puffs registrados';

  @override
  String argArgDaysWithoutData(Object arg1, Object arg2) {
    return '$arg1 $arg2. Dias sem dados não contam como zero.';
  }

  @override
  String get loggedDailyAverage => 'Média diária registrada';

  @override
  String get comparedWithThePreviousMonth => 'Em relação ao mês anterior, com todos os dias registrados nos dois meses.';

  @override
  String get breaksYouConfirmed => 'Pausas que você confirmou.';

  @override
  String get bestStreakThisMonth => 'Melhor sequência no mês';

  @override
  String timeWithinThisMonthAll(Object arg1) {
    return 'Tempo dentro deste mês. Acumulado: $arg1.';
  }

  @override
  String get consistencyThisMonth => 'Consistência no mês';

  @override
  String get yourLongestStreakOfLogged => 'Sua maior sequência de dias registrados dentro da meta.';

  @override
  String get timeWithTheMostEntries => 'Período com mais registros';

  @override
  String get aTimeToNoticeWithout => 'Um horário para observar com cuidado, sem cobrança.';

  @override
  String argStartsHere(Object arg1) {
    return '$arg1 começa daqui.';
  }

  @override
  String get oneStepAtATime394 => 'Um passo\nde cada vez.';

  @override
  String get whatYouWentThroughIs => 'O que você viveu faz parte da sua jornada.';

  @override
  String get shareMyMonth => 'Compartilhar meu mês';

  @override
  String get previewSocialSharingIsNot => 'Prévia • envio para redes sociais ainda não disponível';

  @override
  String myArg(Object arg1) {
    return 'Meu $arg1';
  }

  @override
  String argMyBestStreak(Object arg1) {
    return '$arg1\nMinha melhor sequência';
  }

  @override
  String argArgOfConsistency(Object arg1, Object arg2) {
    return '$arg1 $arg2 de consistência';
  }

  @override
  String get oneStepAtATime401 => 'Um passo de cada vez.';

  @override
  String get off => 'Desligadas';

  @override
  String argPerDay(Object arg1) {
    return '$arg1 por dia';
  }

  @override
  String get remindersAtAmPmAnd => 'Lembretes às 9h, 15h e/ou 20h, conforme a frequência. Sem cobrança.';

  @override
  String get notificationsWereNotAuthorizedYou => 'As notificações não foram autorizadas. Você pode permitir nos Ajustes do sistema.';

  @override
  String get openSettingsDesvapeNotifications => 'Abra Ajustes → DesVape → Notificações.';

  @override
  String get openSettings => 'Abrir Ajustes';

  @override
  String get account => 'Conta';

  @override
  String signInMethodArg(Object arg1) {
    return 'Acesso: $arg1';
  }

  @override
  String get changePassword => 'Alterar senha';

  @override
  String get weSentYouALink => 'Enviamos um link para definir uma nova senha.';

  @override
  String get couldNotSend => 'Não foi possível enviar';

  @override
  String get notifications => 'Notificações';

  @override
  String get mascotAndExperience => 'Mascote e experiência';

  @override
  String get subscription => 'Assinatura';

  @override
  String get desvapeAccessActive => 'DesVape • acesso ativo';

  @override
  String get subscriptionNotYetVerified => 'Assinatura ainda não verificada';

  @override
  String get seePlans => 'Ver planos';

  @override
  String get yourSubscriptionIsActive => 'Sua assinatura está ativa.';

  @override
  String get noActiveSubscriptionWasFound => 'Nenhuma assinatura ativa foi encontrada para esta conta.';

  @override
  String get couldNotVerifyYourPurchases => 'Não foi possível verificar suas compras. Confira sua conexão e tente novamente. Nenhuma compra foi alterada.';

  @override
  String get manageSubscriptionInTheStore => 'Gerenciar assinatura na loja';

  @override
  String get privacyAndData => 'Privacidade e dados';

  @override
  String get whereIsMyDataStored => 'Onde meus dados ficam?';

  @override
  String get yourData => 'Seus dados';

  @override
  String get yourJourneyIsKeptSeparate => 'Sua jornada fica separada por conta. Se ativar a sincronização, metas, gastos estimados, consumo e horários, abstinência, atividades, resultados, aparência, avatar e som são guardados no Supabase. Motivos, gatilhos e intensidades ficam neste aparelho. O Supabase gerencia e-mail, sessão, nome e foto privada.';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get exportData => 'Exportar dados';

  @override
  String get comingInAFutureUpdate => 'Disponível em uma próxima etapa';

  @override
  String get about => 'Sobre';

  @override
  String get support => 'Suporte';

  @override
  String get language => 'Idioma';

  @override
  String get alcohol => 'Álcool';

  @override
  String coinCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString moedas',
      one: '1 moeda',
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
      other: '$countString participantes',
      one: '1 participante',
    );
    return '$_temp0';
  }

  @override
  String penguinAlias(String code) {
    return 'Pinguim $code';
  }

  @override
  String get progressFirstSteps => 'Primeiros passos';

  @override
  String get progressFindingPace => 'Encontrando ritmo';

  @override
  String get progressConsistency => 'Ganhando constância';

  @override
  String get progressSteady => 'Ritmo firme';

  @override
  String get progressGettingStarted => 'Sua jornada está começando';

  @override
  String progressNextStage(String stage) {
    return ' · Próximo: $stage';
  }

  @override
  String get billingMonth => 'mês';

  @override
  String get billingThreeMonths => '3 meses';

  @override
  String freeWeeks(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString semanas grátis',
      one: '1 semana grátis',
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
      other: '$countString meses grátis',
      one: '1 mês grátis',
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
      other: '$countString anos grátis',
      one: '1 ano grátis',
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
      other: '$countString dias com registro',
      one: '1 dia com registro',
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
      other: '$countString dias de consistência',
      one: '1 dia de consistência',
    );
    return '$_temp0';
  }

  @override
  String get reminderChannel => 'Lembretes de pausa';

  @override
  String get reminderMorning1 => 'Um novo dia, no seu ritmo. Qual será sua primeira pausa?';

  @override
  String get reminderMorning2 => 'Seu motivo continua com você. Reserve um instante para lembrá-lo.';

  @override
  String get reminderMorning3 => 'Que tal começar com uma pausa antes do próximo puff?';

  @override
  String get reminderMorning4 => 'Não precisa resolver o dia inteiro. Cuide do próximo passo.';

  @override
  String get reminderMorning5 => 'Deixe uma atividade à mão para quando a vontade aparecer.';

  @override
  String get reminderAfternoon1 => 'Uma pausa cabe no meio do dia. Quer respirar por um minuto?';

  @override
  String get reminderAfternoon2 => 'Se a vontade chegou, uma atividade curta pode ocupar sua atenção.';

  @override
  String get reminderAfternoon3 => 'Como está sua tarde? Registre seu ritmo, sem cobrança.';

  @override
  String get reminderAfternoon4 => 'Seu próximo passo pode ser pequeno. Escolha o que ajuda agora.';

  @override
  String get reminderAfternoon5 => 'Quer mudar o foco? Há uma partida curta esperando por você.';

  @override
  String get reminderEvening1 => 'Antes de encerrar o dia, reconheça uma pausa que fez diferença.';

  @override
  String get reminderEvening2 => 'Se hoje foi difícil, seu caminho continua. Um passo de cada vez.';

  @override
  String get reminderEvening3 => 'A vontade apareceu? Você pode abrir seus motivos e fazer uma pausa.';

  @override
  String get reminderEvening4 => 'Reserve um momento tranquilo para olhar seu progresso de hoje.';

  @override
  String get reminderEvening5 => 'Não precisa fazer tudo agora. Escolha uma pequena pausa para esta noite.';

  @override
  String get accessoryPinkBeanie => 'Gorro rosa';

  @override
  String get accessorySunglasses => 'Óculos escuros';

  @override
  String get accessoryScarf => 'Cachecol';

  @override
  String get accessoryLilacBeanie => 'Gorro lilás';

  @override
  String get accessoryBlueCap => 'Boné azul';

  @override
  String get accessoryDuckHat => 'Chapéu de patinho';

  @override
  String get accessoryPinkBow => 'Laço rosa';

  @override
  String get accessoryGoldCrown => 'Coroa dourada';

  @override
  String get accessoryHeartGlasses => 'Óculos de coração';

  @override
  String get accessoryRoundGlasses => 'Óculos redondos';

  @override
  String get accessoryPinkScarf => 'Cachecol rosa';

  @override
  String get accessoryLilacScarf => 'Cachecol lilás';

  @override
  String get accessoryBowTie => 'Gravata borboleta';

  @override
  String get accessoryHeartNecklace => 'Colar de coração';

  @override
  String get accessoryRainbowScarf => 'Cachecol arco-íris';

  @override
  String get accessoryMirroredGlasses => 'Óculos esportivos espelhados estilo Juliet';

  @override
  String get accessorySportGlasses => 'Óculos esportivos';

  @override
  String get accessoryGoldChain => 'Corrente dourada';

  @override
  String get accessorySilverChain => 'Corrente prateada';

  @override
  String get accessoryBlackFlatCap => 'Boné preto de aba reta';

  @override
  String get accessoryRedBackwardCap => 'Boné vermelho para trás';

  @override
  String get accessoryBrazilBucketHat => 'Chapéu bucket verde e amarelo';

  @override
  String get accessoryBlackBeanie => 'Gorro preto';

  @override
  String get accessoryDarkPlaidScarf => 'Cachecol xadrez escuro';

  @override
  String get accessorySantaHat => 'Gorro de Papai Noel';

  @override
  String get accessoryReindeerAntlers => 'Chifres de rena';

  @override
  String get accessoryCowboyHat => 'Chapéu de cowboy';

  @override
  String get accessoryGamerHeadset => 'Fone gamer';

  @override
  String get accessoryFuturisticVisor => 'Visor futurista';

  @override
  String get accessoryWizardHat => 'Chapéu de mago';

  @override
  String get accessoryIcedChain => 'Corrente cravejada';

  @override
  String get accessorySpaceHelmet => 'Capacete espacial';

  @override
  String get accessorySantaBeard => 'Barba de Papai Noel';

  @override
  String recapRecordedSummary(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString dias com registro',
      one: '1 dia com registro',
    );
    return '$_temp0. Dias sem dados não contam como zero.';
  }

  @override
  String missionProgress(int steps, int target) {
    final intl.NumberFormat stepsNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String stepsString = stepsNumberFormat.format(steps);
    final intl.NumberFormat targetNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String targetString = targetNumberFormat.format(target);

    return '$stepsString de $targetString';
  }

  @override
  String get recapLower => 'menor';

  @override
  String get recapHigher => 'maior';

  @override
  String get authenticatedAccount => 'conta autenticada';

  @override
  String addedCoins(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString moedas',
      one: '1 moeda',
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
  String get signInSeparator => 'ou';

  @override
  String communityRank(int position) {
    final intl.NumberFormat positionNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String positionString = positionNumberFormat.format(position);

    return '$positionStringº';
  }

  @override
  String communityXp(int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String xpString = xpNumberFormat.format(xp);

    return '$xpString XP';
  }
}
