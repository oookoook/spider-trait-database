<template>
  <v-data-table
      :headers="headers"
      :footer-props="footerProps"
      :items="items"
      :options.sync="options"
      :server-items-length="total"
      :loading="loading"
      sort-by="date"
      :sort-desc="true"
      show-expand     
    >

    <template v-slot:item.date="{ item }">
      {{ item.date.substr(0,10) }}
    </template>

    <template v-slot:item.state="{ item }">
      <info-icon color="success" v-if="item.state == 'approved'" icon="mdi-checkbox-marked-outline" :text="getStateTooltip(item.state)" />
      <info-icon color="error" v-if="item.state == 'rejected'" icon="mdi-exclamation-thick" :text="getStateTooltip(item.state)" />
      <info-icon color="info" v-if="item.state == 'created'" icon="mdi-pencil" :text="getStateTooltip(item.state)"/>
      <info-icon color="warning" v-if="item.state == 'reviewed'" icon="mdi-stamper" :text="getStateTooltip(item.state)"/>
    </template>

  <template v-slot:item.restricted="{ item }">
      <info-icon color="warning" text="Restricted access" v-if="item.restricted" icon="mdi-lock-outline"></info-icon>
      <info-icon color="success" text="Free access" icon="mdi-lock-open-outline" v-else></info-icon>
    </template>

    <template v-slot:expanded-item="{ headers, item }">
      <td :colspan="headers.length">
        <v-container>
        <h3>Message</h3>
        <p v-if="item.message">{{ item.message }}</p>
        <p v-else>No message</p>
        <h3>Notes</h3>
        <p  v-if="item.notes">{{ item.notes }}</p>
        <p v-else>No notes</p>
        </v-container>
      </td>
    </template>

    <template v-slot:item.actions="{ item }">
      <entity-link-cell v-if="canEdit(item.state)" tooltip="Edit or delete the dataset" :link="`/prepare/${item.id}`" icon="mdi-pencil" />
      <action-button tooltip v-if="canDelete(item.state)" icon="mdi-delete-forever-outline" text="Permanently delete" @click="$emit('remove', item)"/>
      <entity-link-cell v-if="canDelete(item.state)" tooltip="Transfer data back to import editor" :link="`/prepare/transfer/${item.id}`" icon="mdi-table-edit" />
      <entity-link-cell v-if="item.state == 'approved'" tooltip="Set as filter in the data explorer" :link="`/data/order/${(item.order || currentOrder || '').toLowerCase()}/dataset/${item.id}`" icon="mdi-filter" />
      <entity-link-cell v-if="item.state == 'approved'" tooltip="View detail" :link="`/${(item.order || currentOrder || '').toLowerCase()}/datasets/${item.id}`" icon="mdi-eye-outline" />
    </template>

    <template v-slot:no-data>
          <slot />
    </template>

    </v-data-table>
</template>

<script>

import ListTable from '../mixins/list-table'
import ActionButton from './ActionButton'
import InfoIcon from './InfoIcon'

export default {
  name: 'ImportsTable',
  mixins: [ ListTable ],
  components: { ActionButton, InfoIcon },
  props: { editor: Boolean },
  data () {
    return {
      headers: [
        { text: 'Name', value: 'name' },
        { text: 'Order', value: 'order_id' },
        { text: 'Created', value: 'date'},
        { text: 'State', value: 'state'},
        { text: 'Uploader', value: 'uploader' },
        //{ text: 'Uploader e-mail', value: 'email' },
        { text: 'Authors', value: 'authors' },
        { text: 'Restricted access', value: 'restricted'},
        { text: 'Notes & Messages', value: 'data-table-expand', sortable: false},
        
        { text: 'Actions', value: 'actions', sortable: false }
      ]
    }
  },
  computed: {
    currentOrder() {
      return this.$store.state.imports.order;
    }
  },
  watch: {
  },
  methods: {
    canEdit(state) {
      return (!this.editor && (state == 'created' || state == 'rejected')) || (this.editor && state =='reviewed');
    },
    canDelete(state) {
      return this.editor && state == 'approved';
    },
    getStateTooltip(state) {
      if(!this.editor) {
        switch(state) {
          case 'created': return 'Created - you can edit the data';
          case 'reviewed': return 'Reviewed - the dataset is being approved by the editor';
          case 'rejected': return 'Rejected by editor - See the message for more details';
          case 'approved': return 'Approved by editor and published';
        }
      } else {
        switch(state) {
          case 'created': return 'Created - the contributor is preparing the data';
          case 'reviewed': return 'Reviewed - you can edit, approve or reject the dataset';
          case 'rejected': return 'Rejected - the contributor has to fix the problems';
          case 'approved': return 'Approved and published';
        } 
      }
    },
  },
  created () {

  },
  mounted () {
  }
}
</script>
<style scoped>

</style>
