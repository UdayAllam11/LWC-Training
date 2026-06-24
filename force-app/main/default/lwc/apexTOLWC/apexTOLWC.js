import { LightningElement,wire } from 'lwc';

import getAccountList from '@salesforce/apex/AccountHelper.getAccountList';

export default class ApexTOLWC extends LightningElement {
    @wire(getAccountList) account;
}