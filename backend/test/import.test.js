const {test} = require('node:test');
const assert = require('node:assert/strict');
const createImport = require('../api/import');

async function saveRow(body) {
    let saved;
    let finishValidation;
    const validated = new Promise(resolve => { finishValidation = resolve; });
    const imports = createImport({
        addSynonyms() {},
        async query({table, values}) {
            if (table === 'dataset') return [{id: 1}];
            saved = values[0];
        },
        async getConnection() { return {}; },
        async cquery() {},
        releaseConnection() { finishValidation(); }
    });

    await imports.updateRow({id: '1', row: '2'}, body, {isEditor: true});
    await validated;
    return saved;
}

test('single-row edits save empty and whitespace-only strings as null', async () => {
    const saved = await saveRow({
        location: {abbrev: ' \t\n'},
        locality: '',
        note: ' keep surrounding spaces ',
        value: {raw: '0'}
    });

    assert.equal(saved.location_abbrev, null);
    assert.equal(saved.locality, null);
    assert.equal(saved.note, ' keep surrounding spaces ');
    assert.equal(saved.value, '0');
    assert.equal(saved.value_numeric, 0);
    assert.ok(!Object.hasOwn(saved, 'location_lat'));
});

test('single-row edits clear derived values when their source is cleared', async () => {
    const saved = await saveRow({
        location: {coords: {lat: {raw: ' '}, lon: {raw: null}}},
        altitude: {raw: '\t'},
        eventDate: {text: ''}
    });

    for (const column of ['location_lat', 'location_lon', 'location_lat_conv', 'location_lon_conv',
        'altitude', 'altitude_numeric', 'event_date', 'event_date_start', 'event_date_end']) {
        assert.equal(saved[column], null, column);
    }
    assert.ok(!Object.hasOwn(saved, 'value_numeric'));
});
