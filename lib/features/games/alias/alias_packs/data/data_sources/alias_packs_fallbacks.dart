import 'package:bardak/core/localizations/app_locale.dart';
import 'package:bardak/features/games/alias/alias_packs/domain/entities/alias_pack_entity.dart';

/// Bundled fallback packs (names only, no words) shown when nothing is
/// cached yet.
List<AliasPackEntity> fallbackAliasPacksFor(AppLocale locale) {
  return switch (locale) {
    .en => _enPacks,
    .ru => _ruPacks,
    .am => _amPacks,
  };
}

const _enPacks = [
  AliasPackEntity(
    id: 'all',
    name: 'All words',
    words: [],
    image: '',
    imageBlurHash: 'L3D^7uL,%PrX_NsSxXRk0FuKD~pH',
  ),
  AliasPackEntity(
    id: 'famous_people',
    name: 'Famous people',
    words: [],
    image: '',
    imageBlurHash: 'L3CtL1Ot0000tjf-nzIo00Vr~D_3',
  ),
  AliasPackEntity(
    id: 'football',
    name: 'Football',
    words: [],
    image: '',
    imageBlurHash: 'LQP:39ozS#smxFj[j[bH_~adsAWq',
  ),
  AliasPackEntity(
    id: 'games',
    name: 'Games',
    words: [],
    image: '',
    imageBlurHash: 'L5N6li*I0#:==Ko}s:ae.nQSBhF=',
  ),
  AliasPackEntity(
    id: 'geography',
    name: 'Geography',
    words: [],
    image: '',
    imageBlurHash: 'LMRtt9s;nQ#S#=jZjtW._.OSbtOE',
  ),
  AliasPackEntity(
    id: 'movies',
    name: 'Movies',
    words: [],
    image: '',
    imageBlurHash: 'LMMX_MRks+RkxCoLayoK{IoyWFt6',
  ),
  AliasPackEntity(
    id: 'music',
    name: 'Music',
    words: [],
    image: '',
    imageBlurHash: 'L4F4{}s=92EAs@azWXkC0IWA.3-i',
  ),
];

const _ruPacks = [
  AliasPackEntity(
    id: 'all',
    name: 'Все слова',
    words: [],
    image: '',
    imageBlurHash: 'L3D^7uL,%PrX_NsSxXRk0FuKD~pH',
  ),
  AliasPackEntity(
    id: 'famous_people',
    name: 'Знаменитости',
    words: [],
    image: '',
    imageBlurHash: 'L3CtL1Ot0000tjf-nzIo00Vr~D_3',
  ),
  AliasPackEntity(
    id: 'football',
    name: 'Футбол',
    words: [],
    image: '',
    imageBlurHash: 'LQP:39ozS#smxFj[j[bH_~adsAWq',
  ),
  AliasPackEntity(
    id: 'games',
    name: 'Игры',
    words: [],
    image: '',
    imageBlurHash: 'L5N6li*I0#:==Ko}s:ae.nQSBhF=',
  ),
  AliasPackEntity(
    id: 'geography',
    name: 'География',
    words: [],
    image: '',
    imageBlurHash: 'LMRtt9s;nQ#S#=jZjtW._.OSbtOE',
  ),
  AliasPackEntity(
    id: 'movies',
    name: 'Кино',
    words: [],
    image: '',
    imageBlurHash: 'LMMX_MRks+RkxCoLayoK{IoyWFt6',
  ),
  AliasPackEntity(
    id: 'music',
    name: 'Музыка',
    words: [],
    image: '',
    imageBlurHash: 'L4F4{}s=92EAs@azWXkC0IWA.3-i',
  ),
];

const _amPacks = [
  AliasPackEntity(
    id: 'all',
    name: 'Հիմնական',
    words: [],
    image: '',
    imageBlurHash: 'L3D^7uL,%PrX_NsSxXRk0FuKD~pH',
  ),
  AliasPackEntity(
    id: 'famous_people',
    name: 'Հայտնի մարդիկ',
    words: [],
    image: '',
    imageBlurHash: 'L3CtL1Ot0000tjf-nzIo00Vr~D_3',
  ),
  AliasPackEntity(
    id: 'football',
    name: 'Ֆուտբոլ',
    words: [],
    image: '',
    imageBlurHash: 'LQP:39ozS#smxFj[j[bH_~adsAWq',
  ),
  AliasPackEntity(
    id: 'geography',
    name: 'Աշխարհագրություն',
    words: [],
    image: '',
    imageBlurHash: 'LMRtt9s;nQ#S#=jZjtW._.OSbtOE',
  ),
  AliasPackEntity(
    id: 'music',
    name: 'Երաժշտություն',
    words: [],
    image: '',
    imageBlurHash: 'L4F4{}s=92EAs@azWXkC0IWA.3-i',
  ),
];
