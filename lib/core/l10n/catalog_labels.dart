import 'generated/app_localizations.dart';

String accessoryLabel(AppLocalizations s, String id, String fallback) {
  switch (id) {
    case 'cowboy_hat':
      return s.accessoryCowboyHat;
    case 'gamer_headset':
      return s.accessoryGamerHeadset;
    case 'futuristic_visor':
      return s.accessoryFuturisticVisor;
    case 'wizard_hat':
      return s.accessoryWizardHat;
    case 'iced_chain':
      return s.accessoryIcedChain;
    case 'space_helmet':
      return s.accessorySpaceHelmet;
  }
  if (s.localeName.startsWith('pt')) return fallback;
  return switch (id) {
    'pink_beanie' => s.accessoryPinkBeanie,
    'sunglasses' => s.accessorySunglasses,
    'scarf' => s.accessoryScarf,
    'lilac_beanie' => s.accessoryLilacBeanie,
    'blue_cap' => s.accessoryBlueCap,
    'duck_hat' => s.accessoryDuckHat,
    'pink_bow' => s.accessoryPinkBow,
    'gold_crown' => s.accessoryGoldCrown,
    'heart_glasses' => s.accessoryHeartGlasses,
    'round_glasses' => s.accessoryRoundGlasses,
    'pink_scarf' => s.accessoryPinkScarf,
    'lilac_scarf' => s.accessoryLilacScarf,
    'bow_tie' => s.accessoryBowTie,
    'heart_necklace' => s.accessoryHeartNecklace,
    'rainbow_scarf' => s.accessoryRainbowScarf,
    'mirrored_glasses' => s.accessoryMirroredGlasses,
    'sport_glasses' => s.accessorySportGlasses,
    'gold_chain' => s.accessoryGoldChain,
    'silver_chain' => s.accessorySilverChain,
    'black_flat_cap' => s.accessoryBlackFlatCap,
    'red_backward_cap' => s.accessoryRedBackwardCap,
    'brazil_bucket_hat' => s.accessoryBrazilBucketHat,
    'black_beanie' => s.accessoryBlackBeanie,
    'dark_plaid_scarf' => s.accessoryDarkPlaidScarf,
    'santa_hat' => s.accessorySantaHat,
    'reindeer_antlers' => s.accessoryReindeerAntlers,
    'santa_beard' => s.accessorySantaBeard,
    _ => fallback,
  };
}
