using HelpdeskService from '../../srv/helpdesk-service';

annotate HelpdeskService.Tickets with @(
    UI.LineItem : [
        {
            $Type : 'UI.DataField',
            Label : 'Ticket Number',
            Value : ticketNumber,
        },
        {
            $Type : 'UI.DataField',
            Label : 'Subject',
            Value : subject,
        },
        {
            $Type : 'UI.DataField',
            Label : 'Status',
            Value : status,
        },
        {
            $Type : 'UI.DataField',
            Label : 'Priority',
            Value : priority,
        },
        {
            $Type : 'UI.DataField',
            Label : 'Category',
            Value : category.name,
        },
        {
            $Type : 'UI.DataField',
            Label : 'Assigned Agent',
            Value : assignee.name,
        },
    ],

    UI.HeaderInfo : {
        TypeName       : 'Ticket',
        TypeNamePlural : 'Tickets',
        Title          : { Value : ticketNumber },
        Description    : { Value : subject },
    },

    UI.SelectionFields : [
        status,
        priority,
        category_ID,
        assignee_ID,
    ],

    UI.Facets : [
        {
            $Type  : 'UI.ReferenceFacet',
            ID     : 'GeneralInfo',
            Label  : 'General Information',
            Target : '@UI.FieldGroup#GeneralInfo',
        },
        {
            $Type  : 'UI.ReferenceFacet',
            ID     : 'Comments',
            Label  : 'Ticket Comments',
            Target : 'comments/@UI.LineItem',
        },
    ],

    UI.FieldGroup #GeneralInfo : {
        $Type : 'UI.FieldGroupType',
        Data  : [
            {
                $Type : 'UI.DataField',
                Value : ticketNumber,
            },
            {
                $Type : 'UI.DataField',
                Value : subject,
            },
            {
                $Type : 'UI.DataField',
                Value : description,
            },
            {
                $Type : 'UI.DataField',
                Value : status,
            },
            {
                $Type : 'UI.DataField',
                Value : priority,
            },
        ],
    },
);

annotate HelpdeskService.Tickets with {
    ticketNumber @Common.Label : 'Ticket Number';
    subject      @Common.Label : 'Subject';
    status       @Common.Label : 'Status';
    priority     @Common.Label : 'Priority';
    category     @Common.Label : 'Category';
    assignee     @Common.Label : 'Assigned Agent';

    category @Common.ValueList : {
        $Type          : 'Common.ValueListType',
        CollectionPath : 'Categories',
        Parameters     : [
            {
                $Type             : 'Common.ValueListParameterInOut',
                LocalDataProperty : category_ID,
                ValueListProperty : 'ID',
            },
            {
                $Type             : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty : 'name',
            },
        ],
    };

    assignee @Common.ValueList : {
        $Type          : 'Common.ValueListType',
        CollectionPath : 'Agents',
        Parameters     : [
            {
                $Type             : 'Common.ValueListParameterInOut',
                LocalDataProperty : assignee_ID,
                ValueListProperty : 'ID',
            },
            {
                $Type             : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty : 'name',
            },
            {
                $Type             : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty : 'email',
            },
        ],
    };
};

annotate HelpdeskService.Comments with @(
    UI.LineItem : [
        {
            $Type : 'UI.DataField',
            Label : 'Ticket',
            Value : ticket.ticketNumber,
        },
        {
            $Type : 'UI.DataField',
            Label : 'Created At',
            Value : createdAt,
        },
        {
            $Type : 'UI.DataField',
            Label : 'Comment',
            Value : text,
        },
    ]
);
