const { mathjax } = require('mathjax-full/js/mathjax.js'),
  { TeX } = require('mathjax-full/js/input/tex.js'),
  { SVG } = require('mathjax-full/js/output/svg.js'),
  { liteAdaptor } = require('mathjax-full/js/adaptors/liteAdaptor.js'),
  { RegisterHTMLHandler } = require('mathjax-full/js/handlers/html.js');
require('mathjax-full/js/input/tex/ams/AmsConfiguration.js');
let ad = liteAdaptor();
RegisterHTMLHandler(ad);
let doc = mathjax.document('', {
  InputJax: new TeX({ packages: ['base', 'ams'] }),
  OutputJax: new SVG({ fontCache: 'none' }),
});
module.exports = (s) => ad.outerHTML(doc.convert(s, { display: true }));
if (require.main === module)
  console.log(
    module
      .exports(String.raw`f_n=440\cdot 2^{\frac{n-69}{12}}`)
      .replace(/ d="[^"]*"/g, ''),
  );
