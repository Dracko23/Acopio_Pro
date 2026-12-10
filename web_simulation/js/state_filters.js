((root) => {
  const namespace = (root.LactoRutaModules ||= {});
  const initialState = { view: 'inicio', query: '', status: 'Todas', route: 'Todas' };

  function reduce(state, event) {
    switch (event.type) {
      case 'view': return { ...state, view: event.value, query: '', status: 'Todas', route: 'Todas' };
      case 'query': return { ...state, query: event.value };
      case 'status': return { ...state, status: event.value };
      case 'route': return { ...state, route: event.value };
      default: return state;
    }
  }

  function filterDeliveries(records, { status = 'Todas', route = 'Todas', query = '' } = {}) {
    const needle = query.trim().toLocaleLowerCase();
    return records.filter((record) => {
      const matchesStatus = status === 'Todas' || record.status === status;
      const matchesRoute = route === 'Todas' || record.route === route;
      const haystack = `${record.producer} ${record.community} ${record.route} ${record.lot}`.toLocaleLowerCase();
      return matchesStatus && matchesRoute && (!needle || haystack.includes(needle));
    });
  }

  function filterProducers(producers, query = '') {
    const needle = query.trim().toLocaleLowerCase();
    return producers.filter((producer) => `${producer.name} ${producer.community} ${producer.code} ${producer.route}`.toLocaleLowerCase().includes(needle));
  }

  namespace.state = { initialState, reduce, filterDeliveries, filterProducers };
})(window);
