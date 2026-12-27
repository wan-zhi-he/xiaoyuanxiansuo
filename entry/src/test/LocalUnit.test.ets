import { describe, it, expect } from '@ohos/hypium';
import { createInitState, DRAWER_PASSWORD, GameState } from '../main/ets/model/GameTypes';
import {
  collectClueLogic,
  openDrawerLogic,
  talkAdminLogic,
  associateCluesLogic
} from '../main/ets/model/GameLogic';

function stateWithClues(clueIds: string[]): GameState {
  let state: GameState = createInitState();
  for (let i = 0; i < clueIds.length; i++) {
    state = collectClueLogic(state, clueIds[i]);
  }
  return state;
}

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

    it('管理员首次对话只增加一次进度且不直接给线索C', 0, () => {
      const initial: GameState = createInitState();
      const result = talkAdminLogic(initial);

      expect(result.event).assertEqual('first');
      expect(result.state.flags.talkedAdmin).assertTrue();
      expect(result.state.clues.length).assertEqual(0);
      expect(result.state.clues.includes('deduction_c')).assertFalse();
      expect(result.state.progress).assertEqual(1);
      // 原状态不应被修改。
      expect(initial.flags.talkedAdmin).assertFalse();
      expect(initial.progress).assertEqual(0);
    });

    it('未获得线索A时重复询问管理员不会坦白或获得线索C', 0, () => {
      const first = talkAdminLogic(createInitState());
      const again = talkAdminLogic(first.state);

      expect(again.event).assertEqual('again');
      expect(again.state.clues.includes('deduction_c')).assertFalse();
      expect(again.state.progress).assertEqual(first.state.progress);
      expect(again.state.flags.talkedAdmin).assertTrue();
    });

    it('获得线索A后管理员坦白并获得线索C', 0, () => {
      let state: GameState = stateWithClues(['bookmark', 'recorder', 'tea']);
      state = talkAdminLogic(state).state;
      state = associateCluesLogic(state, ['tea', 'bookmark', 'recorder']).state;
      const progressBefore: number = state.progress;

      const result = talkAdminLogic(state);

      expect(result.event).assertEqual('confession');
      expect(result.state.clues.includes('deduction_c')).assertTrue();
      expect(result.state.clues.filter((id: string) => id === 'deduction_c').length).assertEqual(1);
      expect(result.state.flags.talkedAdmin).assertTrue();
      expect(result.state.progress).assertEqual(progressBefore + 1);
    });

    it('管理员坦白后再次对话不重复获得线索C', 0, () => {
      let state: GameState = stateWithClues(['bookmark', 'recorder', 'tea']);
      state = talkAdminLogic(state).state;
      state = associateCluesLogic(state, ['bookmark', 'recorder', 'tea']).state;
      const confessed = talkAdminLogic(state).state;
      const cluesBefore: string[] = [...confessed.clues];
      const progressBefore: number = confessed.progress;

      const again = talkAdminLogic(confessed);

      expect(again.event).assertEqual('afterConfession');
      expect(again.state.clues.length).assertEqual(cluesBefore.length);
      expect(again.state.clues.filter((id: string) => id === 'deduction_c').length).assertEqual(1);
      expect(again.state.progress).assertEqual(progressBefore);
    });

    it('联想线索A时六种选择顺序都能成功', 0, () => {
      const orders: string[][] = [
        ['bookmark', 'recorder', 'tea'],
        ['bookmark', 'tea', 'recorder'],
        ['recorder', 'bookmark', 'tea'],
        ['recorder', 'tea', 'bookmark'],
        ['tea', 'bookmark', 'recorder'],
        ['tea', 'recorder', 'bookmark']
      ];
      for (let i = 0; i < orders.length; i++) {
        const before: GameState = stateWithClues(['bookmark', 'recorder', 'tea']);
        const result = associateCluesLogic(before, orders[i]);

        expect(result.result).assertEqual('success');
        expect(result.clueId).assertEqual('deduction_a');
        expect(result.state.clues.includes('deduction_a')).assertTrue();
        expect(result.state.progress).assertEqual(before.progress + 1);
        expect(before.clues.includes('deduction_a')).assertFalse();
      }
    });

    it('联想线索B时六种选择顺序都能成功', 0, () => {
      const orders: string[][] = [
        ['seal', 'note', 'diary'],
        ['seal', 'diary', 'note'],
        ['note', 'seal', 'diary'],
        ['note', 'diary', 'seal'],
        ['diary', 'seal', 'note'],
        ['diary', 'note', 'seal']
      ];
      for (let i = 0; i < orders.length; i++) {
        const before: GameState = stateWithClues(['seal', 'note', 'diary']);
        const result = associateCluesLogic(before, orders[i]);

        expect(result.result).assertEqual('success');
        expect(result.clueId).assertEqual('deduction_b');
        expect(result.state.clues.includes('deduction_b')).assertTrue();
        expect(result.state.progress).assertEqual(before.progress + 1);
        expect(before.clues.includes('deduction_b')).assertFalse();
      }
    });

    it('不包含完整组合的联想失败且状态不变', 0, () => {
      const before: GameState = stateWithClues(['bookmark', 'recorder', 'tea', 'seal', 'note', 'diary']);
      const result = associateCluesLogic(before, ['bookmark', 'recorder', 'seal']);

      expect(result.result).assertEqual('failed');
      expect(result.clueId).assertEqual('');
      expect(result.state.clues.length).assertEqual(before.clues.length);
      expect(result.state.progress).assertEqual(before.progress);
      expect(result.state.clues.includes('deduction_a')).assertFalse();
      expect(result.state.clues.includes('deduction_b')).assertFalse();
    });

    it('少于两条线索不能进行联想', 0, () => {
      const before: GameState = stateWithClues(['bookmark', 'recorder', 'tea']);
      const emptyResult = associateCluesLogic(before, []);
      const oneResult = associateCluesLogic(before, ['bookmark']);

      expect(emptyResult.result).assertEqual('invalid');
      expect(oneResult.result).assertEqual('invalid');
      expect(oneResult.state.clues.length).assertEqual(before.clues.length);
      expect(oneResult.state.progress).assertEqual(before.progress);
    });

    it('已经获得的联想线索不会重复加入或增加进度', 0, () => {
      const before: GameState = stateWithClues(['bookmark', 'recorder', 'tea']);
      const first = associateCluesLogic(before, ['bookmark', 'recorder', 'tea']);
      const again = associateCluesLogic(first.state, ['tea', 'recorder', 'bookmark']);

      expect(first.result).assertEqual('success');
      expect(again.result).assertEqual('already');
      expect(again.clueId).assertEqual('deduction_a');
      expect(again.state.clues.filter((id: string) => id === 'deduction_a').length).assertEqual(1);
      expect(again.state.clues.length).assertEqual(first.state.clues.length);
      expect(again.state.progress).assertEqual(first.state.progress);
    });
  });
}
