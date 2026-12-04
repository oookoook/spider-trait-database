<template>
    <v-container fluid>
    <h4>Authors list</h4>
    <div v-if="decodeError" style="white-space: pre-wrap; overflow-wrap: anywhere;">{{ value }}</div>
    <v-input :value="formatError || ''" :rules="[formatRule]" :hide-details="!formatError"
        :error-messages="formatError ? [formatError] : []" />
    <v-row v-for="(a,i) in authors" :key="`author${i}`">
        <v-col cols="3">
        <v-text-field ref="authorNames" required label="Name" hint="First Last (Jane Li), Family, Given (García Hernández, Luis), or surname and initials (Řezáč M.)"
            :readonly="readonly" :value="a.name" @input="updateAuthor(a, 'name', $event)" :rules="[nameRule]"/>
        </v-col>
        <v-col cols="4">
        <v-text-field label="ORCID" :readonly="readonly" :value="a.orcid" @input="updateAuthor(a, 'orcid', $event)"
            prefix="https://orcid.org/" placeholder="0000-0000-0000-0000"/>
        </v-col>
        <v-col cols="4">
        <v-text-field label="Affiliation" :readonly="readonly" :value="a.affiliation" @input="updateAuthor(a, 'affiliation', $event)" />
        </v-col>
        <v-col cols="1" class="pt-3">
            <action-button icon="mdi-delete" :disabled="readonly" tooltip text="Remove author" @click="remove(i)"/>
        </v-col>
    </v-row>
    <action-button icon="mdi-plus" :disabled="readonly || !!decodeError" text="Add author" @click="add" color="primary" />
    </v-container>
</template>
<script>
import ActionButton from './ActionButton.vue';
import {AUTHORS_MAX_LENGTH, encodeAuthors, parseAuthors} from '../shared/dataset-authors.mjs';
export default {
    name: 'DatasetAuthorsEditor',
    components: { ActionButton },
    props: { value: String, readonly: Boolean },
    data() {
        return {
            authors: [],
            decodeError: null,
            edited: false,
            emittedValue: null
        }
    },
    computed: {
        encoded() {
            try {
                return {value: encodeAuthors(this.authors.filter(a => a.name?.trim())), error: null};
            } catch (error) {
                return {value: null, error: error.message};
            }
        },
        formatError() {
            if (this.decodeError || this.encoded.error) {
                return this.decodeError || this.encoded.error;
            }
            const value = this.edited ? this.encoded.value : this.value;
            return value != null && [...value].length > AUTHORS_MAX_LENGTH
                ? `Authors must be at most ${AUTHORS_MAX_LENGTH} characters.` : null;
        }
    },
    watch: {
        value(value) {
            if (value !== this.emittedValue || this.emittedValue === null) {
                this.updateAuthors();
            }
            this.emittedValue = null;
        }
    },
    methods: {
        nameRule(value) {
            return !!value?.trim() || 'Name is required';
        },
        formatRule() {
            return this.formatError || true;
        },
        validate() {
            (this.$refs.authorNames || []).forEach(field => field.validate(true));
            return this.authors.every(author => this.nameRule(author.name) === true) && this.formatRule() === true;
        },
        updateAuthor(author, key, value) {
            if (this.readonly) {
                return;
            }
            const hadName = !!author.name?.trim();
            author[key] = value;
            if (hadName || author.name?.trim()) {
                this.updateValue();
            }
        },
        updateValue() {
            if (this.readonly || this.decodeError) {
                return;
            }
            this.edited = true;
            if (!this.formatError && this.encoded.value !== (this.value ?? '')) {
                const value = this.encoded.value;
                this.emittedValue = value;
                this.$emit('input', value);
            }
        },
        updateAuthors() {
            this.edited = false;
            try {
                this.authors = parseAuthors(this.value);
                this.decodeError = null;
            } catch (error) {
                this.authors = [];
                this.decodeError = error.message;
            }
        },
        add() {
            this.authors.push({ name: null, affiliation: null, orcid: null });
        },
        remove(i) {
            const [author] = this.authors.splice(i, 1);
            if (author.name?.trim()) {
                this.updateValue();
            }
        }
    },
    created() {
        this.updateAuthors();
    }
}
</script>