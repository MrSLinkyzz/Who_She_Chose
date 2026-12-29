// Checks the project's GML for mistakes: syntax, unknown names, wrong arguments.
import { GameMakerProject } from '@bscotch/gamemaker-project';
import { analyzeProject, fileDiagnostics } from '@bscotch/gml-parser';
import fs from 'fs';
const project = await GameMakerProject.open('../..'), analyzer = await analyzeProject(project);
let count = 0;
for (const asset of project.assets.values ? project.assets.values() : project.assets) for (const f of asset.gmlFiles || []) {
  const file = (f.path || f).replace(/^.*?(objects|scripts)\//, '$1/'), text = fs.readFileSync('../../' + file, 'utf8');
  for (const d of fileDiagnostics(analyzer, file)) {
    // The store is empty until something is added to it
    if (d.message === 'Unused function `wsc_add_item`') continue;
    count++; console.log(`${file}:${text.slice(0, d.start ?? 0).split('\n').length} ${d.severity} ${d.message}`); }
}
console.log(count + ' problems'); process.exit(count ? 1 : 0);
