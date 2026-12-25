(function () {
  var doc = document.body.getAttribute('data-doc');
  var target = document.getElementById('content');
  function add(tag, text, cls) {
    var el = document.createElement(tag);
    el.textContent = text;
    if (cls) el.className = cls;
    target.appendChild(el);
    return el;
  }
  fetch('../assets/assets/legal/' + doc + '.txt', { cache: 'no-cache' })
    .then(function (r) { if (!r.ok) throw new Error(r.status); return r.text(); })
    .then(function (raw) {
      var list = null;
      raw.split('\n').forEach(function (line) {
        line = line.replace(/\s+$/, '');
        if (!line.trim()) return;
        if (line.indexOf('- ') === 0) {
          if (!list) { list = document.createElement('ul'); target.appendChild(list); }
          var li = document.createElement('li');
          li.textContent = line.slice(2);
          list.appendChild(li);
          return;
        }
        list = null;
        if (line.indexOf('## ') === 0) add('h2', line.slice(3));
        else if (line.indexOf('# ') === 0) { add('h1', line.slice(2)); document.title = line.slice(2) + ' · Khaja Attariya'; }
        else if (line.indexOf('! ') === 0) add('p', line.slice(2), 'notice');
        else add('p', line.trim());
      });
    })
    .catch(function () {
      add('p', 'This page could not be loaded. Please open it from the Khaja Attariya app.', 'notice');
    });
})();
