public class ContactTriggerApex {
    
    public static void HandlerContactType(List<Contact> NewContact, Map<ID,Contact> OldMapCont){
        
        Set<ID> ContactAccIDList = New Set<ID>();
        for(Contact Con:NewContact ){
            
            ContactAccIDList.add(Con.AccountId);
            
            
        }
        
        List<Account> AccountRecs = [SELECT ID, NAME,Platinum_Contact_Field_Change__c FROM ACCOUNT WHERE ID IN:ContactAccIDList]; 
        
        List<Account> AccupdatedList = New List<Account>();
        for(Contact Con:NewContact){
            for(Account Acc: AccountRecs) {
                if(Con.Contact_Type__c == 'Platinum' && Con.Phone!=OldMapCont.get(Con.Id).Phone){
                    
                    Acc.Platinum_Contact_Field_Change__c = '!alert Platinum field has been changed';
                    
                    AccupdatedList.add(Acc);
                    system.debug('Test1' +AccupdatedList );
                    
                }
                
            }
            
        }
        if(AccupdatedList != null){
            system.debug('Test2' +AccupdatedList );
            update AccupdatedList;
            
        }
        
    }
    
    public static void HandlerLocation(List<Contact> newContacts, Map<ID, Contact> oldMapContacts) {
        
        List<Location__c> LocationList = New List<Location__c>();
        List<Location__c> IncrementLocationList = New List<Location__c>();
        List<Location__c> DecrementLocationList = New List<Location__c>();
        List<Location__c> ExistingLocMap = New List<Location__c>();
        if(oldMapContacts!=null){
            ExistingLocMap = [SELECT ID,ContactRel__c FROM Location__c WHERE ContactRel__c IN:oldMapContacts.Keyset()]; 
        }
        if(Trigger.isInsert){
            for(Contact Con:newContacts){
                for(integer i=0;i<Con.Create_N_Locations__c;i++){
                    Location__c Loc = New Location__c();
                    Loc.Name = 'Location_' + i + '_' + Con.Id;
                    Loc.ContactRel__c = Con.Id;
                    LocationList.add(Loc);
                }
                
                if(!LocationList.isEmpty()){
                    insert LocationList;
                }
                
            }
            
            
        }
        else if(Trigger.isUpdate){
            for(Contact Con:newContacts){
                if(Con.Create_N_Locations__c!=oldMapContacts.get(Con.Id).Create_N_Locations__c && oldMapContacts!=null ){
                    if(Con.Create_N_Locations__c > oldMapContacts.get(Con.Id).Create_N_Locations__c ){
                        Integer IncreaseCount = (Integer)(Con.Create_N_Locations__c  - oldMapContacts.get(Con.Id).Create_N_Locations__c);
                        for(integer i=0;i<IncreaseCount;i++){
                            Location__c Loc = New Location__c();
                            Loc.Name = 'Location_' + i + '_' + Con.Id;
                            Loc.ContactRel__c = Con.Id;
                            IncrementLocationList.add(Loc); 
                        }
                        if(IncrementLocationList!=null){
                            insert IncrementLocationList;
                        }
                        
                        
                    }
                    else if(Con.Create_N_Locations__c < oldMapContacts.get(Con.Id).Create_N_Locations__c){
                        Integer DecreaseCount = (Integer) (oldMapContacts.get(Con.Id).Create_N_Locations__c - Con.Create_N_Locations__c );
                        for(Location__c OldLocRec:ExistingLocMap){
                            
                            if(OldLocRec.ContactRel__c==Con.Id){
                                if(DecrementLocationList.size()<DecreaseCount){
                                    DecrementLocationList.add(OldLocRec);  
                                }
                            }
                            
                            
                            
                        }
                        
                        if(DecrementLocationList!=null){
                            delete DecrementLocationList;
                        }
                    }
                    
                    
                    
                }
            }
            
        }
    }
    
    
    
    
    public static void HandlerBeforeInsertConChild(List<Contact> newContacts) {
        
        List<ID> ContactIDList = New List<ID> ();
        for(Contact Con:newContacts){
            ContactIDList.add(Con.AccountId);
            system.debug('test1'+ContactIDList);
        }
        
        Map<ID,Account> AccountDetailMap = New Map<ID,Account>([SELECT ID,Max_Contacts_Allowed__c,(SELECT ID FROM CONTACTS) FROM ACCOUNT WHERE ID IN:ContactIDList]);
        
        for(Contact Con:newContacts){
            
            Account RelatedAccount = AccountDetailMap.get(Con.AccountId);
            if(RelatedAccount!=null){
                Integer NumberofContactsRelToAcc = RelatedAccount.Contacts.Size();
                system.debug('test2'    +NumberofContactsRelToAcc);
                if(RelatedAccount.Max_Contacts_Allowed__c < NumberofContactsRelToAcc){
                    
                    Con.addError('you cannot add Child Contacts as its exceeding Max Field');
                }
                system.debug('test3'    +NumberofContactsRelToAcc);
            }
            
            
            
        }
        
    }
    
    
    public static void HandlerBeforeInsert(List<Contact> newContacts) {
        
        Set<ID> accountIds = new Set<ID>();
        
        // Collect AccountIds from new contacts
        for(Contact con : newContacts) {
            accountIds.add(con.AccountId);
        }
        
        system.debug('account' +accountIds);
        
        // Query related accounts
        Map<ID, Account> accountMap = new Map<ID, Account>([SELECT BillingStreet, BillingCity, BillingCountry FROM Account WHERE ID IN :accountIds]);
        
        // Set mailing addresses based on account billing addresses
        for(Contact con : newContacts) {
            Account relatedAccount = accountMap.get(con.AccountId);
            system.debug('Relaccount' +relatedAccount);
            
            if(relatedAccount != null) {
                con.MailingStreet = relatedAccount.BillingStreet;
                con.MailingCity = relatedAccount.BillingCity;
                con.MailingCountry = relatedAccount.BillingCountry;
            }
        }
    }
    
    public static void HandlerAfterUpdate(List<Contact> NewRec, Map<ID,Contact> OldMapRec){
        
        Set<ID> ContactIDList = New Set<ID> ();
        
        
        
        for(Contact Con:NewRec){
            
            if(OldMapRec!= null && (Con.Email != OldMapRec.get(Con.Id).Email || Con.Phone != OldMapRec.get(Con.Id).Phone) ){
                System.debug('Test run'); 
                ContactIDList.add(con.AccountId);
                system.debug('ContactID'+ContactIDList);
                
            }
        }
        List<Account> AccountRec = [SELECT OwnerId, Owner.Email FROM Account WHERE ID IN:ContactIDList];
        List<String> EmailList =  New List<String>();
        
        for(Account Acc: AccountRec){
            EmailList.add(Acc.Owner.Email);
            system.debug('EmailID'+EmailList);
        }
        
        if(EmailList!=null){
            system.debug('emails'+EmailList);
            Messaging.SingleEmailMessage[] Messages = new List<Messaging.SingleEmailMessage> ();  
            for(ID AccID:ContactIDList){
                Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
                message.toAddresses = EmailList;
                message.subject = 'Email/Phone Modified In Ur Contact';
                message.plainTextBody = 'Your Email/Phone has been modifiled';
                messages.add(message);
                
                
                
            }
            Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);  
            
        }
        
        
        
        
        
    }
    
    
    
    
    
    public static void HandlerAfterInsert(List<Contact> NewRec){
        
        List<ContactShare> ConList = New List<ContactShare>();
        for(Contact Con:NewRec){
            ContactShare ConShare= New ContactShare();
            ConShare.ContactId = Con.Id;
            ConShare.ContactAccessLevel = 'Edit';
            ConShare.RowCause = 'Manual';
            ConShare.UserOrGroupId = '00G5j000005lqNfEAI';
            ConList.add(ConShare);
            
        }
        if(ConList!=null){
            insert ConList;
        }
    }
    
    
}