// Verify the production and clean takes independently of Godot instance IDs.
// 30 fps movie frames and 48 kHz sample positions refer to the same source.
const fs = require('node:fs')
const path = require('node:path')
const assert = require('node:assert/strict')
const root = process.env.TAKES || '/tmp'
const count = 330
function source(stage, cut) {
  const file = path.join(root,stage,cut + '.jsonl')
  const rows = fs.readFileSync(file,'utf8').trim().split('\n').map(JSON.parse)
  const ids = new Map()
  for (const row of rows)
    for (const u of row.units)
      if (!ids.has(u.id)) ids.set(u.id,ids.size)
  for (const row of rows) {
    for (const u of row.units) {
      u.id = ids.get(u.id)
      if (u.target !== -1) {
        assert(ids.has(u.target),'Unknown target')
        u.target = ids.get(u.target)
      }
    }
  }
  return rows
}
function cutStart(stage) {
  if(!['grave_bell','iron_wall'].includes(stage)) throw new Error('Unknown stage')
  const rows = source(stage,'clean')
  const ref = source(stage,'game')
  assert.equal(rows.length,ref.length)
  let phase = ''
  let previous
  const marks = []
  for (const [i,row] of rows.entries()) {
    assert.deepStrictEqual(row,ref[i],stage + ' mismatched sample ' + row.f)
    assert.equal(row.f,rows[0].f+i)
    if ('speed' in row) assert.equal(row.speed,0)
    const steps = row.units.filter(u=>!u.team).map(u=>u.live?(u.step??'-'):'x').join('')
    if (phase !== row.phase || steps !== previous) {
      marks.push([row.f-1,row.phase,steps])
      previous = steps
      phase = row.phase
    }
  }
  // Show three seconds of planning in the opener. In the second take,
  // preserve the same time on either side of the wave break after any tempo change.
  const start = stage === 'grave_bell' ? 11 : rows.find(r=>r.phase==='interval').f-1-153
  assert(start>=rows[0].f-1 && start+count<=rows.at(-1).f)
  if (process.env.SHOW_TIMING)
    console.error(stage,rows.length,'matching samples',marks)
  return start
}
if(require.main === module) console.log(cutStart(process.argv[2]))
module.exports = {cutStart, count}
