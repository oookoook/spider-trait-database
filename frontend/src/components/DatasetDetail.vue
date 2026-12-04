<template>
  <v-card :loading="loading">
      <v-card-title v-if="item">{{ item.name }} </v-card-title>
      <v-card-subtitle><v-breadcrumbs class="px-0" :items="breadcrumbs"/></v-card-subtitle>
      <v-card-text v-if="item">
      {{ item.notes }}
      </v-card-text>
        <v-list  v-if="item" three-line>
          <list-item title="DOI" icon="mdi-protocol" >
            <a v-if="item.doi" :href="`https://doi.datacite.org/dois/${encodeURIComponent(item.doi)}`">{{ item.doi}}</a>
            <span v-else>Not assigned</span>
          </list-item>
          <list-item title="Uploader" :text="item.uploader" icon="mdi-account" />
          <list-item v-if="showUpdate" title="Uploader contact" :text="item.email" icon="mdi-at" :link="`mailto:${item.email}`" link-icon="mdi-email-outline" link-tooltip="Send an email to the uploader" external/>
          <list-item title="First author ORCID" v-if="item.orcid" :text="item.orcid" icon="mdi-email-edit-outline" />
          <list-item title="Uploaded" :text="new Date(item.date).toISOString().substring(0,10)" icon="mdi-calendar" />
          <list-item title="Record count" :text="item.records" icon="mdi-numeric" />
          <list-item title="State" icon="mdi-checkbox-marked-outline" ><span style="text-transform: capitalize;">{{item.state}}</span></list-item>
          <list-item title="Restricted access" :icon="item.restricted ? 'mdi-lock-outline' : 'mdi-lock-open-outline'"><span v-if="item.restricted" class="warning--text">Restricted</span><span v-else>Free</span></list-item>    
          <list-item title="Author email(s)" v-if="showUpdate && item.authorsEmail" :text="item.authorsEmail" icon="mdi-email-edit-outline" />
          <v-subheader inset class="overline">Authors</v-subheader>
          <v-alert v-if="authorList.error" type="error" text>
            {{ authorList.error }}
            <div style="white-space: pre-wrap; overflow-wrap: anywhere;">{{ item.authors }}</div>
          </v-alert>
          <list-item v-for="(a,i) in authorList.authors" :title="a.name" :key="`author${i}`" icon="mdi-account-edit-outline" :text="getAuthorText(a)" :link="getAuthorLink(a)" link-tooltip="View ORCID profile" external />
        </v-list>
        <v-card-actions  v-if="item">
          <v-btn text :to="`/data/order/${currentOrder}/dataset/${item.id}`"><v-icon left>mdi-filter</v-icon>Set as filter in the data explorer</v-btn>
          <v-btn v-if="showUpdate" text color="warning" @click="$emit('edit')"><v-icon left>mdi-pencil-outline</v-icon>Edit</v-btn>
          <v-btn v-if="showUpdate" text color="warning" :to="`/prepare/transfer/${item.id}`"><v-icon left>mdi-table-edit</v-icon>Edit the data</v-btn>
          <action-button icon="mdi-protocol" :loading="doiLoading" v-if="showUpdate && doiCreationAllowed" @click="createDoi" color="primary" text="Create DOI" />
          <action-button icon="mdi-refresh" :loading="doiLoading" v-if="showUpdate && item.doi" @click="updateFromDoi" color="warning" text="Update dataset from DOI" />
          <action-button icon="mdi-protocol" :loading="doiLoading" v-if="showUpdate && item.doiEditUrl" :link="item.doiEditUrl" external color="warning" text="Edit DOI record" />
        </v-card-actions>
      <!--  -->
  </v-card>
</template>

<script>

import ListItem from '../components/ListItem'
import ActionButton from '../components/ActionButton.vue'
import {parseAuthors} from '../shared/dataset-authors.mjs'

export default {
  name: 'DatasetDetail',
  components: {
    ListItem,
    ActionButton
  },
  props: { item: Object, loading: Boolean, showUpdate: Boolean, breadcrumbs: Array },
  data () {
    return {
      doiLoading: false,
    }
  },
  computed: {
    authorList() {
      try {
        return {authors: parseAuthors(this.item?.authors), error: null};
      } catch (error) {
        return {authors: [], error: error.message};
      }
    },
    doiCreationAllowed() {
      if(!this.item) {
        return false;
      }
      return !this.item.doi && this.authorList.authors.length > 0 && this.item.state == 'approved';
    },
    currentOrder() {
      return this.$store.state.datasets.order;
    }
  },
  watch: {

  },
  methods: {
    async createDoi() {
      this.doiLoading = true;
      try {
        const result = await this.$store.dispatch('doi/create', { id: this.item.id });
        if (result?.id) {
          await this.$store.dispatch('datasets/get', { id: this.item.id });
          this.$store.dispatch('notify', { text: 'DOI record created.' });
        }
      } finally {
        this.doiLoading = false;
      }
    },
    async updateFromDoi() {
      this.doiLoading = true;
      try {
        const dataset = await this.$store.dispatch('doi/get', { id: this.item.id });
        if (!dataset) {
          return;
        }
        if (dataset.name === this.item.name && dataset.authors === this.item.authors) {
          this.$store.dispatch('notify', { text: 'Dataset is up-to-date.' });
          return;
        }
        const result = await this.$store.dispatch('datasets/update', dataset);
        if (result?.id) {
          this.$store.dispatch('notify', { text: 'Dataset was updated.' });
          await this.$store.dispatch('datasets/get', { id: this.item.id });
        }
      } finally {
        this.doiLoading = false;
      }
    },
    getAuthorText(a) {
      let info = [];
      if(a.affiliation) {
        info.push(a.affiliation);
      }
      if(a.orcid) {
        info.push(`ORCID ${a.orcid}`);
      }
      return info.join(', ');
    },
    getAuthorLink(a) {
      if(!a.orcid) {
        return null;
      }
      return `https://orcid.org/${a.orcid}`;
    }

  },
  created () {

  },
  mounted () {
  }
}
</script>
<style scoped>

</style>
