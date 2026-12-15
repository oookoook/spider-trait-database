const {test} = require('node:test');
const assert = require('node:assert/strict');
const axios = require('axios');
const fs = require('node:fs/promises');
const {createRequire} = require('node:module');
const vm = require('node:vm');
const {parseAuthors, encodeAuthors, splitPersonalName} = require('../../frontend/src/shared/dataset-authors.mjs');
const settings = require('../settings');
const doi = require('../util/doi');
const datasets = require('../api/datasets');

const authorText = 'García Hernández, Luis Fernando [0000-0002-1825-0097] (Institute A, Unit B / C) / Řezáč M.';

test('round-trips an ordered list with a compound name and a slash inside an affiliation', () => {
    const text = authorText;
    const authors = parseAuthors(text);
    assert.deepEqual(authors, [
        {name: 'García Hernández, Luis Fernando', orcid: '0000-0002-1825-0097', affiliation: 'Institute A, Unit B / C'},
        {name: 'Řezáč M.', orcid: null, affiliation: null}
    ]);
    assert.equal(encodeAuthors(authors), text);
});

test('normalizes metadata order, ORCID prefixes and outer whitespace without changing internal text', () => {
    const authors = parseAuthors('  A/B ( Institute (Unit  A / B) ) [ https://orcid.org/id ] / Lee, Kim  ');
    assert.deepEqual(authors, [
        {name: 'A/B', orcid: 'id', affiliation: 'Institute (Unit  A / B)'},
        {name: 'Lee, Kim', orcid: null, affiliation: null}
    ]);
    assert.equal(encodeAuthors(authors), 'A/B [id] (Institute (Unit  A / B)) / Lee, Kim');
    assert.equal(encodeAuthors([
        Object.freeze({name: '  Jane  Li  ', orcid: ' https://orcid.org/id ', affiliation: '   '})
    ]), 'Jane  Li [id]');
    assert.deepEqual(parseAuthors('A\t/\tB'), [{name: 'A\t/\tB', orcid: null, affiliation: null}]);
});

test('round-trips bare slashes that cannot become separators', () => {
    const text = '/ Team A / Team B /';
    const authors = parseAuthors(text);
    assert.deepEqual(authors.map(author => author.name), ['/ Team A', 'Team B /']);
    assert.equal(encodeAuthors(authors), text);
});

test('handles absent author lists without producing placeholder rows', () => {
    for (const value of [null, undefined, '', ' \t ']) {
        assert.deepEqual(parseAuthors(value), []);
    }
    assert.equal(encodeAuthors([]), '');
});

test('splits display names according to comma, trailing initial and natural order rules', () => {
    for (const [name, familyName, givenName] of [
        ['García Hernández, Luis Fernando', 'García Hernández', 'Luis Fernando'],
        ['Q, Jane', 'Q', 'Jane'],
        ['Řezáč M', 'Řezáč', 'M'],
        ['Řezáč M.', 'Řezáč', 'M.'],
        ['García Hernández L.\tF.', 'García Hernández', 'L.\tF.'],
        ['Smith Ř.', 'Smith', 'Ř.'],
        ['Jane Li', 'Li', 'Jane'],
        ['  Luis Fernando\tGarcía  ', 'García', 'Luis Fernando'],
        ['Smith', 'Smith', null]
    ]) {
        assert.deepEqual(splitPersonalName(name), {familyName, givenName}, name);
    }
    assert.throws(() => splitPersonalName('Smith,'), /Author 1:.*comma/);
});

test('rejects malformed entries and identifies their positions without echoing the author list', () => {
    for (const [text, message] of [
        [' / Alice', /Author 1:.*name/],
        ['Alice / ', /Author 2:.*name/],
        ['Alice / / Bob', /Author 2:.*name/],
        ['Alice / [id]', /Author 2:.*name/],
        ['Alice / Bob (Unit [A)]', /Author 2:.*unbalanced/],
        ['Alice / Bob]', /Author 2:.*unbalanced/],
        ['Alice [id] [other]', /Author 1:.*duplicate ORCID/],
        ['Alice (Unit A) (Unit B)', /Author 1:.*duplicate affiliation/],
        ['Alice [id] extra (Unit)', /Author 1:.*unexpected text/],
        ['Alice (Unit) extra / Bob', /Author 1:.*unexpected text/],
        ['Alice []', /Author 1:.*empty metadata/],
        ['Lee, Kim, Park', /Author 1:.*comma/],
        ['Lee, ', /Author 1:.*comma/]
    ]) {
        assert.throws(() => parseAuthors(text), error => {
            assert.match(error.message, message);
            assert.ok(!error.message.includes(text));
            return true;
        });
    }
});

test('refuses structured values that cannot be represented as one author', () => {
    for (const [author, message] of [
        [{name: ''}, /Author 2:.*name/],
        [{name: 'Lee,'}, /Author 2:.*comma/],
        [{name: 'A / B'}, /Author 2:.*reserved delimiter/],
        [{name: '/ Bob'}, /Author 2:.*reserved delimiter/],
        [{name: 'Bob [name]'}, /Author 2:.*reserved delimiter/],
        [{name: 'Bob', affiliation: 'A) (B'}, /Author 2:.*unbalanced/],
        [{name: 'Bob', orcid: 'https://orcid.org/https://orcid.org/id'}, /Author 2:.*ORCID/]
    ]) {
        assert.throws(() => encodeAuthors([{name: 'Alice'}, author]), message);
    }
    assert.throws(() => encodeAuthors([{name: 'Alice /'}, {name: 'Bob'}]), /Author 1:.*reserved delimiter/);
});

const auth = {isEditor: true};
const dataset = {id: 42, name: 'Dataset', authors: authorText, records: 5, order: 'Scorpiones'};
const doiId = '10.1234/fixture';

function fakeDb(current) {
    const save = async ({body, validate}) => {
        const result = validate ? await validate(body) : true;
        if (result !== true) {
            return {error: 'validation', validation: result};
        }
        Object.assign(current, body);
        return {id: current.id};
    };
    return {
        addSynonyms() {},
        async prepareListResponse() { return {count: 1}; },
        async query({sql}) {
            if (sql.startsWith('SELECT id FROM dataset')) return current.id == null ? [] : [{id: current.id}];
            if (sql.includes('FROM dataset WHERE')) return [{...current}];
            throw new Error(`Unexpected query: ${sql}`);
        },
        createEntity: save,
        updateEntity: save,
        endPool() {}
    };
}

function mockDoiGet(t, attributes) {
    return t.mock.method(axios, 'get', async url => {
        assert.equal(url, `/dois/${doiId}`);
        return {status: 200, data: {data: {id: doiId, attributes}}};
    });
}

test('exports structured DOI creators and reconstructs the exact stored string on GET', async t => {
    const converted = doi.convertDataset({...dataset, date: new Date(2025, 0, 1)}, null, 'publish');
    assert.deepEqual(converted.authors, [
        {
            name: 'García Hernández, Luis Fernando', familyName: 'García Hernández', givenName: 'Luis Fernando',
            affiliation: [{name: 'Institute A, Unit B / C'}],
            nameIdentifiers: [{
                schemeUri: 'https://orcid.org',
                nameIdentifier: 'https://orcid.org/0000-0002-1825-0097',
                nameIdentifierScheme: 'ORCID'
            }]
        },
        {name: 'Řezáč M.', familyName: 'Řezáč', givenName: 'M.', affiliation: [], nameIdentifiers: []}
    ]);
    assert.equal(converted.year, 2025);
    mockDoiGet(t, {titles: [{title: dataset.name}], creators: converted.authors});
    assert.deepEqual((await doi.getDoi(doiId)).spidertraits, {name: dataset.name, authors: authorText});
    assert.deepEqual(doi.convertDataset({...dataset, authors: 'Smith'}, 2026).authors,
        [{name: 'Smith', familyName: 'Smith', affiliation: [], nameIdentifiers: []}]);
});

test('refresh encodes DataCite display names, string and object affiliations, and only ORCID identifiers', async t => {
    const creators = [
        {name: 'Lee, Kim', givenName: 'Do not substitute', affiliation: ['Unit A, B / C', 'ignored'],
            nameIdentifiers: [{nameIdentifierScheme: 'ISNI', nameIdentifier: 'other'}]},
        {name: 'Jane Li', affiliation: [{name: 'Unit D'}]},
        {name: 'Smith'}
    ];
    mockDoiGet(t, {titles: [{title: dataset.name}], creators});
    const existing = {...dataset, authors: 'Lee, Kim, Jane Li, Smith', date: new Date(), imported: 3, doi: doiId};
    const api = datasets(fakeDb(existing));
    const {spidertraits} = await api.getDoi({id: dataset.id}, auth);
    assert.equal(spidertraits.authors, 'Lee, Kim (Unit A, B / C) / Jane Li (Unit D) / Smith');
    assert.deepEqual(await api.update({id: dataset.id}, spidertraits, auth), {id: dataset.id});
    assert.equal(existing.authors, spidertraits.authors);

    creators[1].affiliation = [{}];
    await assert.rejects(() => doi.getDoi(doiId), /Author 2:.*affiliation/);
});

test('locks DOI display strings exactly, even in a draft and with the ID only in the URL', async t => {
    const creators = doi.convertDataset(dataset, 2026).authors;
    mockDoiGet(t, {titles: [{title: dataset.name}], state: 'draft', creators});
    const existing = {...dataset, doi: doiId};
    const api = datasets(fakeDb(existing));
    const {id, ...body} = dataset;
    assert.deepEqual(await api.update({id}, {...body, notes: 'Updated notes'}, auth), {id});
    const result = await api.update({id}, {...body, authors: encodeAuthors(parseAuthors(authorText).reverse())}, auth);
    assert.deepEqual(result, {error: 'validation', validation: 'Name or Authors do not match the DOI information.'});
    assert.equal(existing.authors, authorText);
});

test('validates name syntax and the exact Unicode storage limit on dataset writes', async () => {
    const api = datasets(fakeDb({}));
    const atLimit = '\u{10400}'.repeat(1024);
    const create = authors => api.create({name: dataset.name, authors}, auth);
    assert.equal((await create(atLimit)).error, undefined);
    assert.equal((await create(`${atLimit}a`)).validation, 'Authors must be at most 1024 characters.');
    assert.match((await create('Jane Li / Smith,')).validation, /Author 2:.*comma/);
    assert.equal((await create(null)).error, undefined);
});

test('single and batch DOI creation send the same creators and lowercase order URL', async t => {
    const post = t.mock.method(axios, 'post', async (url, body) => {
        assert.equal(url, '/dois');
        assert.deepEqual(body.data.attributes.creators, doi.convertDataset(dataset, 2026).authors);
        assert.equal(body.data.attributes.url, `${settings.baseUrl}/scorpiones/datasets/42`);
        return {status: 201, data: {data: {id: doiId}}};
    });
    const {order, ...fields} = dataset;
    const current = {...fields, order_id: order, date: new Date(), imported: 3};
    const db = fakeDb(current);
    const api = datasets(db);
    await api.createDoi({id: dataset.id}, {}, auth);
    delete current.doi;
    const batchPath = require.resolve('../util/doi-batch-creator');
    const batchRequire = createRequire(batchPath);
    await vm.runInNewContext(await fs.readFile(batchPath, 'utf8'), {
        require: name => name === '../util/db-client' ? db : batchRequire(name),
        process: {argv: ['', batchPath, '0', '1']},
        console: {log() {}}
    }, {filename: batchPath});
    assert.equal(post.mock.callCount(), 2);
    delete current.doi;
    current.authors = null;
    await assert.rejects(() => api.createDoi({id: dataset.id}, {}, auth), /At least one author/);
    current.authors = authorText;
    delete current.order_id;
    await assert.rejects(() => api.createDoi({id: dataset.id}, {}, auth), /A dataset order is required/);
    assert.equal(post.mock.callCount(), 2);
});
