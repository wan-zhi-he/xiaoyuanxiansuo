import { describe, it, expect } from '@ohos/hypium';
import { createInitState, DRAWER_PASSWORD } from '../main/ets/model/GameTypes';
import { collectClueLogic, openDrawerLogic } from '../main/ets/model/GameLogic';

export default function localUnitTest() {
  describe('GameLogic', () => {
    it('正常获得线索时进度增加', 0, () => {
      let state = createInitState();
      expect(state.progress).assertEqual(0);
      expect(state.clues.length).assertEqual(0);

      state = collectClueLogic(state, 'note');

      expect(state.clues.includes('note')).assertTrue();
      expect(state.clues.length).assertEqual(1);
      expect(state.progress).assertEqual(1);
    });

    it('重复获得同一条线索不重复增加进度', 0, () => {
      let state = createInitState();
      state = collectClueLogic(state, 'note');
      const progressBefore: number = state.progress;

      const duplicated = collectClueLogic(state, 'note');

      expect(duplicated.clues.length).assertEqual(1);
      expect(duplicated.clues.includes('note')).assertTrue();
      expect(duplicated.progress).assertEqual(progressBefore);
    });

    it('没有便签或密码错误时不能打开抽屉', 0, () => {
      // 没有便签时，即使输入正确密码也不能打开抽屉。
      const withoutNote = createInitState();
      const noNoteResult = openDrawerLogic(withoutNote, DRAWER_PASSWORD);
      expect(noNoteResult.result).assertEqual('noNote');
      expect(noNoteResult.state.flags.drawerOpen).assertFalse();
      expect(noNoteResult.state.clues.includes('diary')).assertFalse();
      expect(noNoteResult.state.progress).assertEqual(0);

      // 有便签但密码错误时，同样不能打开抽屉。
      let withNote = createInitState();
      withNote = collectClueLogic(withNote, 'note');
      const wrongPasswordResult = openDrawerLogic(withNote, '0000');
      expect(wrongPasswordResult.result).assertEqual('wrongPassword');
      expect(wrongPasswordResult.state.flags.drawerOpen).assertFalse();
      expect(wrongPasswordResult.state.clues.includes('diary')).assertFalse();
      expect(wrongPasswordResult.state.progress).assertEqual(withNote.progress);
    });
  });
}
