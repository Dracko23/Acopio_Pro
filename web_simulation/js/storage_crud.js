((root) => {
  const namespace = (root.LactoRutaModules ||= {});

  function read(key, fallback) {
    try {
      const stored = JSON.parse(root.localStorage.getItem(key));
      return stored === null ? fallback() : stored;
    } catch (_) {
      return fallback();
    }
  }

  function write(key, value) {
    root.localStorage.setItem(key, JSON.stringify(value));
    return value;
  }

  namespace.storage = {
    loadCollection(key, seed) {
      const value = read(key, () => seed.slice());
      return Array.isArray(value) ? value : seed.slice();
    },
    saveCollection: write,
    loadHistory(key) {
      const value = read(key, () => []);
      return Array.isArray(value) ? value : [];
    },
    create(collection, item) {
      return [...collection, item];
    },
    update(collection, id, item) {
      return collection.map((current) => current.id === id ? item : current);
    },
    remove(collection, id) {
      return collection.filter((current) => current.id !== id);
    }
  };
})(window);
