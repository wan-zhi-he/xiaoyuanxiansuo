/**
 * 线索插画的统一资源入口。
 * 插画都由原始线索素材重新调色、补光并装进同一套暗酒红 / 古金画框，
 * 让它们和旧图书馆场景的色调保持一致。
 */
export function getClueArt(clueId: string): Resource {
  if (clueId === 'note') {
    return $rawfile('clue/note.png');
  }
  if (clueId === 'bookmark') {
    return $rawfile('clue/bookmark.png');
  }
  if (clueId === 'tea') {
    return $rawfile('clue/tea.png');
  }
  if (clueId === 'diary') {
    return $rawfile('clue/diary.png');
  }
  if (clueId === 'recorder') {
    return $rawfile('clue/recorder.png');
  }
  if (clueId === 'seal') {
    return $rawfile('clue/seal.png');
  }
  if (clueId === 'deduction_a') {
    return $rawfile('clue/recorder.png');
  }
  if (clueId === 'deduction_b') {
    return $rawfile('clue/diary.png');
  }
  if (clueId === 'deduction_c') {
    return $rawfile('clue/note.png');
  }
  return $rawfile('clue/note.png');
}
