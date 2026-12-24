const fs = require('fs');
const path = require('path');
const vm = require('vm');
const root = path.resolve(__dirname, '..', 'dist');
const context = {setInterval(){}};
vm.createContext(context);
for (const name of ['lessons.js','expanded-content.js','exam-content.js','reading-extra.js','production-extra.js','basics-content.js','alphabet-content.js','listening-extra.js','mock-content.js','mock-paper-2.js','new-ui.js']) {
  vm.runInContext(fs.readFileSync(path.join(root, name), 'utf8'), context, {filename:name});
}
const json = vm.runInContext('JSON.stringify({course:COURSE,notes:LESSON_NOTES,basics:BASICS,exam:EXAM_CONTENT,listening:LISTENING_EXTRA,mock:MOCK,mock2:MOCK_PAPER_2,writing,speaking,writing2:WRITING_PAPER_2,speaking2:SPEAKING_PAPER_2})',context);
const out = process.argv[2];
if (!out) throw new Error('Output path required');
fs.mkdirSync(path.dirname(out), {recursive:true});
fs.writeFileSync(out,json);
