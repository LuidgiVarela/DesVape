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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você atravessou $count vontades. Cada pausa faz parte da sua história.',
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
    return 'Peça $position, virada';
  }

  @override
  String memoryVisible(int position, int symbol) {
    return 'Peça $position, símbolo $symbol';
  }

  @override
  String memoryMatched(int symbol) {
    return 'Par encontrado, símbolo $symbol';
  }

  @override
  String shortDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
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
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value puffs/dia',
      one: '1 puff/dia',
    );
    return 'Consumo inicial: $_temp0';
  }

  @override
  String summaryTarget(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value puffs/dia',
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
    return 'Etapa $step de 4';
  }

  @override
  String get todayHeading => 'Hoje, no seu ritmo';

  @override
  String puffCounter(int count, int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$target puffs',
      one: '1 puff',
    );
    return '$count / $_temp0';
  }

  @override
  String remainingPuffs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count puffs restantes para sua meta de hoje.',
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vontades atravessadas hoje',
      one: '1 vontade atravessada hoje',
      zero: '0 vontades atravessadas hoje',
    );
    return '$_temp0';
  }

  @override
  String get personalProgress => 'Seu progresso pessoal';

  @override
  String withinDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias dentro da meta',
      one: '1 dia dentro da meta',
      zero: '0 dias dentro da meta',
    );
    return '$_temp0';
  }

  @override
  String bestStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
      zero: '0 dias',
    );
    return 'Melhor sequência: $_temp0';
  }

  @override
  String durationLabel(int days, int hours, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
      zero: '0 dias',
    );
    String _temp1 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours horas',
      one: '1 hora',
      zero: '0 horas',
    );
    String _temp2 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos',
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
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count puffs',
      one: '1 puff',
      zero: '0 puffs',
    );
    return '$_temp0 · meta $target';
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
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias sem vape',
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
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds segundos',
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
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias grátis',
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
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias grátis para usar o DesVape completo.',
      one: '1 dia grátis para usar o DesVape completo.',
    );
    return '$_temp0';
  }

  @override
  String startTrialDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Começar $days dias grátis',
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
  String activityPhase(int current, int total) {
    return 'Fase $current de $total';
  }

  @override
  String pathCell(int row, int column) {
    return 'Peça na linha $row, coluna $column. Toque para girar.';
  }

  @override
  String gardenPairs(int found, int total) {
    return '$found de $total pares encontrados';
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você atravessou $count vontades. Cada pausa faz parte da sua história.',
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
    return 'Peça $position, virada';
  }

  @override
  String memoryVisible(int position, int symbol) {
    return 'Peça $position, símbolo $symbol';
  }

  @override
  String memoryMatched(int symbol) {
    return 'Par encontrado, símbolo $symbol';
  }

  @override
  String shortDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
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
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value puffs/dia',
      one: '1 puff/dia',
    );
    return 'Consumo inicial: $_temp0';
  }

  @override
  String summaryTarget(int value) {
    String _temp0 = intl.Intl.pluralLogic(
      value,
      locale: localeName,
      other: '$value puffs/dia',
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
    return 'Etapa $step de 4';
  }

  @override
  String get todayHeading => 'Hoje, no seu ritmo';

  @override
  String puffCounter(int count, int target) {
    String _temp0 = intl.Intl.pluralLogic(
      target,
      locale: localeName,
      other: '$target puffs',
      one: '1 puff',
    );
    return '$count / $_temp0';
  }

  @override
  String remainingPuffs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count puffs restantes para sua meta de hoje.',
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vontades atravessadas hoje',
      one: '1 vontade atravessada hoje',
      zero: '0 vontades atravessadas hoje',
    );
    return '$_temp0';
  }

  @override
  String get personalProgress => 'Seu progresso pessoal';

  @override
  String withinDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias dentro da meta',
      one: '1 dia dentro da meta',
      zero: '0 dias dentro da meta',
    );
    return '$_temp0';
  }

  @override
  String bestStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
      zero: '0 dias',
    );
    return 'Melhor sequência: $_temp0';
  }

  @override
  String durationLabel(int days, int hours, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
      zero: '0 dias',
    );
    String _temp1 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours horas',
      one: '1 hora',
      zero: '0 horas',
    );
    String _temp2 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutos',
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
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count puffs',
      one: '1 puff',
      zero: '0 puffs',
    );
    return '$_temp0 · meta $target';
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
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias sem vape',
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
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds segundos',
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
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias grátis',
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
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias grátis para usar o DesVape completo.',
      one: '1 dia grátis para usar o DesVape completo.',
    );
    return '$_temp0';
  }

  @override
  String startTrialDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Começar $days dias grátis',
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
  String activityPhase(int current, int total) {
    return 'Fase $current de $total';
  }

  @override
  String pathCell(int row, int column) {
    return 'Peça na linha $row, coluna $column. Toque para girar.';
  }

  @override
  String gardenPairs(int found, int total) {
    return '$found de $total pares encontrados';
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
}
