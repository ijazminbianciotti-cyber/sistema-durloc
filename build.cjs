const fs=require('fs');fs.mkdirSync('dist',{recursive:true});for(const f of ['index.html','style.css','app.js','catalog.js'])fs.copyFileSync(f,'dist/'+f);
