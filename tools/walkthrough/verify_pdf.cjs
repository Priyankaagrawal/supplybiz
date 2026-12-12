const fs=require('fs'),path=require('path'),crypto=require('crypto');
const root=path.resolve(__dirname,'../..');
const {PDFDocument,PDFName}=require(path.join(root,'node_modules/.pnpm/pdf-lib@1.17.1/node_modules/pdf-lib'));
(async()=>{
 const file=path.join(root,'Software_Flow_Document.pdf'),bytes=fs.readFileSync(file),doc=await PDFDocument.load(bytes);
 const images=doc.context.enumerateIndirectObjects().filter(([,obj])=>obj.dict?.get(PDFName.of('Subtype'))?.toString()==='/Image').length;
 const result={pages:doc.getPageCount(),embeddedImages:images,bytes:bytes.length,sha256:crypto.createHash('sha256').update(bytes).digest('hex'),status:'PARSED'};
 if(result.pages<86||images<86)throw Error('Expected actual chapter pages/images missing');
 fs.writeFileSync(path.join(root,'walkthroughs/pdf-verification.json'),JSON.stringify(result,null,2));console.log(JSON.stringify(result));
})().catch(e=>{console.error(e.message);process.exitCode=1});
