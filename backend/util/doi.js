const axios = require('axios');
const settings = require('../settings');
const {parseAuthors, encodeAuthors, splitPersonalName} = require('../../frontend/src/shared/dataset-authors.mjs');


const convertDataset = (dataset, year, event) => {
    let title = dataset.name;
    let records = dataset.records;
    const authors = parseAuthors(dataset.authors).map(({name, orcid, affiliation}) => {
        const {givenName, familyName} = splitPersonalName(name);
        return {
            name,
            ...(givenName === null ? {} : {givenName}),
            familyName,
            affiliation: affiliation === null ? [] : [{name: affiliation}],
            nameIdentifiers: orcid === null ? [] : [{
                schemeUri: 'https://orcid.org',
                nameIdentifier: `https://orcid.org/${orcid}`,
                nameIdentifierScheme: 'ORCID'
            }]
        };
    });
    if (!authors.length) {
        throw new Error('At least one author is required to create a DOI.');
    }
    if (typeof dataset.order !== 'string' || !dataset.order.trim()) {
        throw new Error('A dataset order is required to create a DOI.');
    }
    const url = `${settings.baseUrl}/${dataset.order.toLowerCase()}/datasets/${dataset.id}`;
    if(!year) {
      year = new Date(dataset.date).getFullYear();
    }

    return {
        title,
        authors,
        url,
        year,
        event,
        records
    }
}

const getEditUrl = (doi) => {
  return `${settings.dataCite.editUrl}/dois/${encodeURIComponent(doi)}/edit`;
}

const createDoi = async ({title, authors, url, year, records, event}) => {
/*
https://api.test.datacite.org/dois
{
  "data": {
    "type": "dois",
    "attributes": {
      "prefix": "10.82248",
      "creators": [{
        "name": "Adam Kučera"
      }],
      "titles": [{
        "title": "Testovací Doi 1"
      }],
      "publisher": "Masaryk University",
      "publicationYear": 2022,
      "types": {
        "resourceTypeGeneral": "Dataset"
      },
      "url": "https://spidertraits.sci.muni.cz/araneae/datasets/1"
    }
  }
}
*/
    let data = {
        "data": {
          "type": "dois",
          "attributes": {
            "prefix": settings.dataCite.prefix,
            "creators": authors,
            "titles": [{
              "title": title
            }],
            "publisher": settings.dataCite.publisher,
            "publicationYear": year,
            "types": {
              "resourceTypeGeneral": "Dataset"
            },
            "sizes": [ `${records} records` ],
            "url": url
          }
        }
      }
    
    if(settings.dataCite.commonAttributes) {
      Object.assign(data.data.attributes, settings.dataCite.commonAttributes);
    }
      
    if(event) {
      data.data.attributes.event = event;
    }
    let res = await axios.post('/dois', data, {
        baseURL: settings.dataCite.url,
        auth: {
            username: settings.dataCite.user,
            password: settings.dataCite.password,
            headers: {
                'Content-Type': 'application/vnd.api+json'
            }
        } 
    });
    if(res.status == 201) {
        return {
          id: res.data.data.id,
          url: getEditUrl(res.data.data.id) 
        }
    } else {
        throw `Creating DOI failed: [${res.data.errors.map(e => e.title).join(',')}]`;
    }
}

const encodeDoiCreators = (creators) => {
    if (!Array.isArray(creators)) {
        throw new Error('Expected a DataCite creators array.');
    }
    return encodeAuthors(creators.map((creator, i) => {
        const {name, nameIdentifiers = [], affiliation = []} = creator ?? {};
        if (!Array.isArray(nameIdentifiers) || !Array.isArray(affiliation)) {
            throw new Error(`Author ${i + 1}: expected DataCite metadata arrays.`);
        }
        const identifier = nameIdentifiers.find(item =>
            typeof item?.nameIdentifierScheme === 'string' && item.nameIdentifierScheme.toUpperCase() === 'ORCID');
        const firstAffiliation = affiliation[0];
        const affiliationName = typeof firstAffiliation === 'string' ? firstAffiliation : firstAffiliation?.name;
        if (identifier && (typeof identifier.nameIdentifier !== 'string' || !identifier.nameIdentifier.trim())) {
            throw new Error(`Author ${i + 1}: expected a DataCite ORCID identifier.`);
        }
        if (affiliation.length && (typeof affiliationName !== 'string' || !affiliationName.trim())) {
            throw new Error(`Author ${i + 1}: expected a DataCite affiliation name.`);
        }
        return {name, orcid: identifier?.nameIdentifier, affiliation: affiliationName};
    }));
};

const getDoi = async (id) => {
    let res = await axios.get(`/dois/${id}`, {
        baseURL: settings.dataCite.url,
        auth: {
            username: settings.dataCite.user,
            password: settings.dataCite.password,
            headers: {
                'Content-Type': 'application/vnd.api+json'
            }
        } 
    });
    if(res.status == 200) {
      let doir = res.data.data;
      doir.editUrl = getEditUrl(id);
      doir.spidertraits = { 
        name: doir.attributes.titles[0].title,
        authors: encodeDoiCreators(doir.attributes.creators)
      }; 
      return doir;
    } else {
        throw new Error(`Getting DOI failed: [${res.data.errors.map(e => e.title).join(',')}]`);
    }
}

const isPublished = async (id) => {
    let doi = await getDoi(id);
    return doi.attributes.state != 'draft';
}

module.exports = {
    convertDataset,
    createDoi,
    getDoi,
    isPublished,
    getEditUrl
}