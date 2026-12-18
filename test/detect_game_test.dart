import 'package:chigacha_android/utils/link_import.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('detectGame', () {
    test('HoYo 連結依 game_biz 判斷遊戲', () {
      expect(
        detectGame(
          'https://public-operation-hkrpg-sg.hoyoverse.com/common/gacha_record/api/getGachaLog?authkey=FAKE&game_biz=hkrpg_global',
        ),
        'hkrpg',
      );
      expect(
        detectGame(
          'https://public-operation-hk4e-sg.hoyoverse.com/gacha_info/api/getGachaLog?authkey=FAKE&game_biz=hk4e_global',
        ),
        'hk4e',
      );
      expect(
        detectGame(
          'https://public-operation-nap-sg.hoyoverse.com/common/gacha_record/api/getGachaLog?authkey=FAKE&game_biz=nap_global',
        ),
        'nap',
      );
    });

    test('鳴潮 Convene 連結依主機名判斷', () {
      expect(
        detectGame(
          'https://aki-gm-resources-oversea.aki-game.net/aki/gacha/index.html#/record?record_id=FAKE',
        ),
        'ww',
      );
    });

    test('判斷不出來回 null', () {
      expect(detectGame('https://example.com/'), isNull);
      expect(detectGame('不是連結'), isNull);
      expect(
        detectGame('https://example.com/?game_biz=unknown_global'),
        isNull,
      );
    });
  });
}
