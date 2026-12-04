export const AUTHORS_MAX_LENGTH = 1024;

const separator = ' / ';
const orcidPrefix = 'https://orcid.org/';
const closers = new Map([['(', ')'], ['[', ']']]);

function authorError(position, message) {
    return new Error(`Author ${position}: ${message}.`);
}

function validateName(value, position) {
    if (typeof value !== 'string' || !value.trim()) {
        throw authorError(position, 'a name is required');
    }
    const name = value.trim();
    if (/[()[\]]/.test(name) || name.includes(separator)) {
        throw authorError(position, 'the name contains a reserved delimiter');
    }
    const comma = name.indexOf(',');
    if (comma !== -1 && (comma !== name.lastIndexOf(',') ||
        !name.slice(0, comma).trim() || !name.slice(comma + 1).trim())) {
        throw authorError(position, 'use one comma between a nonblank family name and given name');
    }
    return name;
}

function readGroupEnd(value, start, position) {
    const expected = [closers.get(value[start])];
    for (let i = start + 1; i < value.length; i++) {
        const char = value[i];
        if (closers.has(char)) {
            expected.push(closers.get(char));
        } else if (char === ')' || char === ']') {
            if (char !== expected.pop()) {
                break;
            }
            if (!expected.length) {
                return i;
            }
        }
    }
    throw authorError(position, 'unbalanced metadata delimiters');
}

function normalizeOrcid(value, position) {
    if (value.startsWith(orcidPrefix)) {
        value = value.slice(orcidPrefix.length).trim();
        if (!value || value.startsWith(orcidPrefix)) {
            throw authorError(position, 'expected one ORCID identifier');
        }
    }
    return value;
}

export function parseAuthors(value) {
    if (value === null || value === undefined) {
        return [];
    }
    if (typeof value !== 'string') {
        throw new Error('Expected an author string.');
    }
    if (!value.trim()) {
        return [];
    }

    const authors = [];
    let start = 0;
    let name = null;
    let orcid = null;
    let affiliation = null;
    for (let i = 0; i <= value.length; i++) {
        const position = authors.length + 1;
        const char = value[i];
        const atSeparator = char === '/' && value.startsWith(separator, i - 1);
        if (atSeparator || i === value.length) {
            const text = value.slice(start, atSeparator ? i - 1 : i).trim();
            if (name !== null && text) {
                throw authorError(position, 'unexpected text after metadata');
            }
            authors.push({name: name ?? validateName(text, position), orcid, affiliation});
            start = i + 1;
            name = orcid = affiliation = null;
        } else if (closers.has(char)) {
            const text = value.slice(start, i).trim();
            if (name === null) {
                name = validateName(text, position);
            } else if (text) {
                throw authorError(position, 'unexpected text after metadata');
            }
            const end = readGroupEnd(value, i, position);
            const metadata = value.slice(i + 1, end).trim();
            if (!metadata) {
                throw authorError(position, 'empty metadata group');
            }
            if (char === '[') {
                if (orcid !== null) {
                    throw authorError(position, 'duplicate ORCID group');
                }
                orcid = normalizeOrcid(metadata, position);
            } else {
                if (affiliation !== null) {
                    throw authorError(position, 'duplicate affiliation group');
                }
                affiliation = metadata;
            }
            i = end;
            start = end + 1;
        } else if (char === ')' || char === ']') {
            throw authorError(position, 'unbalanced metadata delimiters');
        }
    }
    return authors;
}

function encodeMetadata(value, opener, position, label) {
    if (value === null || value === undefined) {
        return '';
    }
    if (typeof value !== 'string') {
        throw authorError(position, `expected a string for ${label}`);
    }
    const text = value.trim();
    if (!text) {
        return '';
    }
    const metadata = opener === '[' ? normalizeOrcid(text, position) : text;
    const group = `${opener}${metadata}${closers.get(opener)}`;
    if (readGroupEnd(group, 0, position) !== group.length - 1) {
        throw authorError(position, 'unbalanced metadata delimiters');
    }
    return ` ${group}`;
}

export function encodeAuthors(authors) {
    if (!Array.isArray(authors)) {
        throw new Error('Expected an array of authors.');
    }
    return Array.from(authors, (author, i) => {
        const position = i + 1;
        const name = validateName(author?.name, position);
        const row = name + encodeMetadata(author.orcid, '[', position, 'ORCID') +
            encodeMetadata(author.affiliation, '(', position, 'affiliation');
        // The spaces supplied by the join can turn a bare slash into a separator.
        const bounded = `${i > 0 ? ' ' : ''}${row}${position < authors.length ? ' ' : ''}`;
        if (bounded.startsWith(separator) || bounded.endsWith(separator)) {
            throw authorError(position, 'the name contains a reserved delimiter');
        }
        return row;
    }).join(separator);
}

export function splitPersonalName(value) {
    const name = validateName(value, 1);
    const comma = name.indexOf(',');
    if (comma !== -1) {
        return {familyName: name.slice(0, comma).trim(), givenName: name.slice(comma + 1).trim()};
    }

    const tokens = [...name.matchAll(/\S+/g)];
    if (tokens.length === 1) {
        return {familyName: name, givenName: null};
    }
    let split = tokens.length;
    while (split > 1 && /^\p{L}\.?$/u.test(tokens[split - 1][0])) {
        split--;
    }
    if (split < tokens.length) {
        const index = tokens[split].index;
        return {familyName: name.slice(0, index).trimEnd(), givenName: name.slice(index)};
    }
    const last = tokens[tokens.length - 1];
    return {familyName: last[0], givenName: name.slice(0, last.index).trimEnd()};
}
