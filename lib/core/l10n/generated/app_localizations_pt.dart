// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'DesVape';

  @override
  String get tagline => 'Um passo de cada vez, no seu ritmo.';

  @override
  String get todayTab => 'Hoje';

  @override
  String get progressTab => 'Progresso';

  @override
  String get profileTab => 'Perfil';

  @override
  String get todayTitle => 'Seu espaço para recomeçar';

  @override
  String get todaySubtitle =>
      'Pequenos passos também contam. Este espaço está sendo preparado para você.';

  @override
  String get previewLabel => 'Prévia · em construção';

  @override
  String get progressTitle => 'Progresso';

  @override
  String get progressDescription =>
      'Seu caminho poderá ser acompanhado por aqui.';

  @override
  String get goalTitle => 'Meta de hoje';

  @override
  String get goalDescription => 'Um espaço para metas que respeitem seu ritmo.';

  @override
  String get timeTitle => 'Tempo sem vape';

  @override
  String get timeDescription =>
      'Seu tempo será mostrado aqui quando você começar.';

  @override
  String get cravingTitle => 'Estou com vontade agora';

  @override
  String get cravingDescription =>
      'Em breve, pequenas atividades para fazer uma pausa.';

  @override
  String get progressPageTitle => 'Cada passo tem seu valor';

  @override
  String get progressPageDescription =>
      'Seu histórico e suas conquistas terão espaço aqui. Ainda não há registros nesta versão.';

  @override
  String get profilePageTitle => 'Do seu jeito';

  @override
  String get profilePageDescription =>
      'Suas preferências ficarão aqui. Esta versão funciona offline e não precisa de conta.';

  @override
  String get adultNotice => 'Para pessoas com 18 anos ou mais.';

  @override
  String get productNotice =>
      'O DesVape não oferece diagnóstico nem tratamento médico.';

  @override
  String get notFoundTitle => 'Página não encontrada';

  @override
  String get backToToday => 'Ir para Hoje';

  @override
  String get loadRetry => 'Não foi possível abrir seus dados. Tentar novamente';

  @override
  String get saveError =>
      'Não foi possível salvar. Seus registros anteriores continuam aqui. Tente novamente.';

  @override
  String get saving => 'Salvando…';

  @override
  String get welcomeTitle => 'Seu ritmo. Seu progresso.';

  @override
  String get welcomeBody =>
      'Reduza ou pare de vapear acompanhando seu progresso de forma simples.';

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
  String get quitExplanation =>
      'Acompanhe seu tempo sem vape e suas conquistas.';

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
  String get invalidSpend =>
      'Informe um valor de 0 a 1.000.000,00, sem separador de milhar.';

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
  String get targetHint =>
      'Sugerimos cerca de 20% a menos. Ajuste para o que parece possível para você.';

  @override
  String get dailyTarget => 'Meta máxima de puffs por dia';

  @override
  String get invalidTarget => 'Escolha uma meta entre 1 e seu consumo inicial.';

  @override
  String get summaryTitle => 'Seu ponto de partida';

  @override
  String get startJourney => 'Começar minha jornada';

  @override
  String summaryPuffs(String value) {
    return 'Consumo inicial: $value puffs/dia';
  }

  @override
  String summaryTarget(String value) {
    return 'Meta inicial: $value puffs/dia';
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
    return 'Etapa $step de 5';
  }

  @override
  String get todayHeading => 'Hoje, no seu ritmo';

  @override
  String puffCounter(int count, int target) {
    return '$count / $target puffs';
  }

  @override
  String remainingPuffs(int count) {
    return '$count puffs restantes para sua meta de hoje.';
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
  String get confirmedDay =>
      'Registros de hoje confirmados. Você ainda pode adicionar puffs.';

  @override
  String get zeroHint =>
      'Nenhum puff registrado ainda. Confirme seus registros para distinguir zero consumo de um dia sem informação.';

  @override
  String get provisionalHint =>
      'Hoje ainda está em andamento. Dias dentro da meta são contados depois que o dia termina.';

  @override
  String cravingsToday(int count) {
    return 'Vontades atravessadas hoje: $count';
  }

  @override
  String get personalProgress => 'Seu progresso pessoal';

  @override
  String withinDays(int count) {
    return 'Dias dentro da meta: $count';
  }

  @override
  String bestStreak(int count) {
    return 'Melhor sequência: $count dias';
  }

  @override
  String durationLabel(int days, int hours, int minutes) {
    return '$days dias, $hours horas e $minutes minutos';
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
  String get moneyExplanation =>
      'Estimativa pelo gasto médio informado e pelos períodos sem uso registrados. Não representa economia comprovada.';

  @override
  String nextQuitMilestone(int days) {
    return 'Próxima conquista: $days dias';
  }

  @override
  String get allMilestones =>
      'Você alcançou os marcos iniciais. Continue no seu ritmo.';

  @override
  String get relapseTitle => 'Registrar uso de vape?';

  @override
  String get relapseBody =>
      'Isso não apaga o progresso que você já fez. Vamos registrar 1 puff e começar uma nova sequência agora, mantendo a anterior.';

  @override
  String get relapseConfirm => 'Registrar e recomeçar';

  @override
  String get cancelButton => 'Cancelar';

  @override
  String get beforeStartUse =>
      'O uso será registrado sem alterar sua data de início.';

  @override
  String get lastSevenDays => 'Últimos 7 dias';

  @override
  String get noRecord => 'Sem informação';

  @override
  String dayRecord(int count, int target) {
    return '$count puffs · meta $target';
  }

  @override
  String get dayInProgress => 'Em andamento';

  @override
  String get withinTarget => 'Dentro da meta';

  @override
  String get aboveTarget => 'Acima da meta';

  @override
  String get noCompletedDays =>
      'A evolução aparecerá após o primeiro dia encerrado com registros.';

  @override
  String evolutionLess(String percent) {
    return 'A média dos dias registrados ficou $percent% abaixo do consumo inicial estimado.';
  }

  @override
  String evolutionMore(String percent) {
    return 'A média dos dias registrados ficou $percent% acima do consumo inicial estimado.';
  }

  @override
  String get historyHint =>
      'Dias sem informação não contam como dias sem consumo. Uma pausa não apaga suas conquistas.';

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
  String get noAchievements =>
      'Suas conquistas aparecerão aqui, um passo de cada vez.';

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
    return '$days dias sem vape';
  }

  @override
  String get cravingHeading => 'Segura só um pouco.';

  @override
  String get cravingBody =>
      'Vamos fazer uma pausa de 60 segundos. Se for confortável, acompanhe a respiração no seu ritmo.';

  @override
  String get breatheIn => 'Inspire suavemente';

  @override
  String get breatheOut => 'Solte o ar devagar';

  @override
  String get breatheOwnPace =>
      'Se preferir, apenas observe o tempo passar. Respire de forma confortável.';

  @override
  String secondsRemaining(int seconds) {
    return '$seconds segundos';
  }

  @override
  String get cravingReady => 'A pausa terminou. Como foi para você?';

  @override
  String get cravingDone => 'Consegui passar por essa vontade';

  @override
  String get cravingFeedback =>
      'Você deu espaço a essa pausa. Um passo de cada vez.';

  @override
  String get leavePause => 'Voltar sem registrar';

  @override
  String get profileLocal =>
      'Seu perfil fica neste aparelho. Não há conta nem sincronização.';

  @override
  String get notificationsNotEnabled =>
      'Notificações não ativadas. Nenhuma permissão foi solicitada.';

  @override
  String profileGoal(String goal) {
    return 'Objetivo: $goal';
  }

  @override
  String dailyAverageSpend(String amount) {
    return 'Gasto médio estimado: $amount/dia';
  }
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');

  @override
  String get appName => 'DesVape';

  @override
  String get tagline => 'Um passo de cada vez, no seu ritmo.';

  @override
  String get todayTab => 'Hoje';

  @override
  String get progressTab => 'Progresso';

  @override
  String get profileTab => 'Perfil';

  @override
  String get todayTitle => 'Seu espaço para recomeçar';

  @override
  String get todaySubtitle =>
      'Pequenos passos também contam. Este espaço está sendo preparado para você.';

  @override
  String get previewLabel => 'Prévia · em construção';

  @override
  String get progressTitle => 'Progresso';

  @override
  String get progressDescription =>
      'Seu caminho poderá ser acompanhado por aqui.';

  @override
  String get goalTitle => 'Meta de hoje';

  @override
  String get goalDescription => 'Um espaço para metas que respeitem seu ritmo.';

  @override
  String get timeTitle => 'Tempo sem vape';

  @override
  String get timeDescription =>
      'Seu tempo será mostrado aqui quando você começar.';

  @override
  String get cravingTitle => 'Estou com vontade agora';

  @override
  String get cravingDescription =>
      'Em breve, pequenas atividades para fazer uma pausa.';

  @override
  String get progressPageTitle => 'Cada passo tem seu valor';

  @override
  String get progressPageDescription =>
      'Seu histórico e suas conquistas terão espaço aqui. Ainda não há registros nesta versão.';

  @override
  String get profilePageTitle => 'Do seu jeito';

  @override
  String get profilePageDescription =>
      'Suas preferências ficarão aqui. Esta versão funciona offline e não precisa de conta.';

  @override
  String get adultNotice => 'Para pessoas com 18 anos ou mais.';

  @override
  String get productNotice =>
      'O DesVape não oferece diagnóstico nem tratamento médico.';

  @override
  String get notFoundTitle => 'Página não encontrada';

  @override
  String get backToToday => 'Ir para Hoje';

  @override
  String get loadRetry => 'Não foi possível abrir seus dados. Tentar novamente';

  @override
  String get saveError =>
      'Não foi possível salvar. Seus registros anteriores continuam aqui. Tente novamente.';

  @override
  String get saving => 'Salvando…';

  @override
  String get welcomeTitle => 'Seu ritmo. Seu progresso.';

  @override
  String get welcomeBody =>
      'Reduza ou pare de vapear acompanhando seu progresso de forma simples.';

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
  String get quitExplanation =>
      'Acompanhe seu tempo sem vape e suas conquistas.';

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
  String get invalidSpend =>
      'Informe um valor de 0 a 1.000.000,00, sem separador de milhar.';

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
  String get targetHint =>
      'Sugerimos cerca de 20% a menos. Ajuste para o que parece possível para você.';

  @override
  String get dailyTarget => 'Meta máxima de puffs por dia';

  @override
  String get invalidTarget => 'Escolha uma meta entre 1 e seu consumo inicial.';

  @override
  String get summaryTitle => 'Seu ponto de partida';

  @override
  String get startJourney => 'Começar minha jornada';

  @override
  String summaryPuffs(String value) {
    return 'Consumo inicial: $value puffs/dia';
  }

  @override
  String summaryTarget(String value) {
    return 'Meta inicial: $value puffs/dia';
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
    return 'Etapa $step de 5';
  }

  @override
  String get todayHeading => 'Hoje, no seu ritmo';

  @override
  String puffCounter(int count, int target) {
    return '$count / $target puffs';
  }

  @override
  String remainingPuffs(int count) {
    return '$count puffs restantes para sua meta de hoje.';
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
  String get confirmedDay =>
      'Registros de hoje confirmados. Você ainda pode adicionar puffs.';

  @override
  String get zeroHint =>
      'Nenhum puff registrado ainda. Confirme seus registros para distinguir zero consumo de um dia sem informação.';

  @override
  String get provisionalHint =>
      'Hoje ainda está em andamento. Dias dentro da meta são contados depois que o dia termina.';

  @override
  String cravingsToday(int count) {
    return 'Vontades atravessadas hoje: $count';
  }

  @override
  String get personalProgress => 'Seu progresso pessoal';

  @override
  String withinDays(int count) {
    return 'Dias dentro da meta: $count';
  }

  @override
  String bestStreak(int count) {
    return 'Melhor sequência: $count dias';
  }

  @override
  String durationLabel(int days, int hours, int minutes) {
    return '$days dias, $hours horas e $minutes minutos';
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
  String get moneyExplanation =>
      'Estimativa pelo gasto médio informado e pelos períodos sem uso registrados. Não representa economia comprovada.';

  @override
  String nextQuitMilestone(int days) {
    return 'Próxima conquista: $days dias';
  }

  @override
  String get allMilestones =>
      'Você alcançou os marcos iniciais. Continue no seu ritmo.';

  @override
  String get relapseTitle => 'Registrar uso de vape?';

  @override
  String get relapseBody =>
      'Isso não apaga o progresso que você já fez. Vamos registrar 1 puff e começar uma nova sequência agora, mantendo a anterior.';

  @override
  String get relapseConfirm => 'Registrar e recomeçar';

  @override
  String get cancelButton => 'Cancelar';

  @override
  String get beforeStartUse =>
      'O uso será registrado sem alterar sua data de início.';

  @override
  String get lastSevenDays => 'Últimos 7 dias';

  @override
  String get noRecord => 'Sem informação';

  @override
  String dayRecord(int count, int target) {
    return '$count puffs · meta $target';
  }

  @override
  String get dayInProgress => 'Em andamento';

  @override
  String get withinTarget => 'Dentro da meta';

  @override
  String get aboveTarget => 'Acima da meta';

  @override
  String get noCompletedDays =>
      'A evolução aparecerá após o primeiro dia encerrado com registros.';

  @override
  String evolutionLess(String percent) {
    return 'A média dos dias registrados ficou $percent% abaixo do consumo inicial estimado.';
  }

  @override
  String evolutionMore(String percent) {
    return 'A média dos dias registrados ficou $percent% acima do consumo inicial estimado.';
  }

  @override
  String get historyHint =>
      'Dias sem informação não contam como dias sem consumo. Uma pausa não apaga suas conquistas.';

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
  String get noAchievements =>
      'Suas conquistas aparecerão aqui, um passo de cada vez.';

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
    return '$days dias sem vape';
  }

  @override
  String get cravingHeading => 'Segura só um pouco.';

  @override
  String get cravingBody =>
      'Vamos fazer uma pausa de 60 segundos. Se for confortável, acompanhe a respiração no seu ritmo.';

  @override
  String get breatheIn => 'Inspire suavemente';

  @override
  String get breatheOut => 'Solte o ar devagar';

  @override
  String get breatheOwnPace =>
      'Se preferir, apenas observe o tempo passar. Respire de forma confortável.';

  @override
  String secondsRemaining(int seconds) {
    return '$seconds segundos';
  }

  @override
  String get cravingReady => 'A pausa terminou. Como foi para você?';

  @override
  String get cravingDone => 'Consegui passar por essa vontade';

  @override
  String get cravingFeedback =>
      'Você deu espaço a essa pausa. Um passo de cada vez.';

  @override
  String get leavePause => 'Voltar sem registrar';

  @override
  String get profileLocal =>
      'Seu perfil fica neste aparelho. Não há conta nem sincronização.';

  @override
  String get notificationsNotEnabled =>
      'Notificações não ativadas. Nenhuma permissão foi solicitada.';

  @override
  String profileGoal(String goal) {
    return 'Objetivo: $goal';
  }

  @override
  String dailyAverageSpend(String amount) {
    return 'Gasto médio estimado: $amount/dia';
  }
}
