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
            $Type                     : 'UI.DataField',
            Label                     : 'Status',
            Value                     : status,
            Criticality               : statusCriticality,
            CriticalityRepresentation : #WithIcon,
        },
        {
            $Type                     : 'UI.DataField',
            Label                     : 'Priority',
            Value                     : priority,
            Criticality               : priorityCriticality,
            CriticalityRepresentation : #WithoutIcon,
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
                $Type                     : 'UI.DataField',
                Value                     : status,
                Criticality               : statusCriticality,
                CriticalityRepresentation : #WithIcon,
            },
            {
                $Type                     : 'UI.DataField',
                Value                     : priority,
                Criticality               : priorityCriticality,
                CriticalityRepresentation : #WithoutIcon,
            },
            {
                $Type : 'UI.DataField',
                Label : 'Assignee',
                Value : assignee_ID,
            },
            {
                $Type : 'UI.DataField',
                Label : 'Category',
                Value : category_ID,
            },
        ],
    },

    UI.Identification : [
        {
            $Type  : 'UI.DataFieldForAction',
            Action : 'HelpdeskService.closeTicket',
            Label  : 'Close Ticket',
        },
    ],

);

annotate HelpdeskService.Tickets with {
    ticketNumber @Common.Label : 'Ticket Number';
    subject      @Common.Label : 'Subject';
    description  @Common.Label : 'Description';
    status       @Common.Label : 'Status'         @Common.ValueListWithFixedValues: true;
    priority     @Common.Label : 'Priority'       @Common.ValueListWithFixedValues: true;
    category @(
        Common.Label : 'Category',
        Common.Text  : {
            $value              : category.name,
            @UI.TextArrangement : #TextOnly,
        }
    );
    assignee @(
        Common.Label : 'Assigned Agent',
        Common.Text  : {
            $value              : assignee.name,
            @UI.TextArrangement : #TextOnly,
        }
    );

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

annotate HelpdeskService.Tickets with actions {
    closeTicket @(
        Common.IsActionCritical,
        Common.SideEffects : {
            $Type            : 'Common.SideEffectsType',
            TargetProperties : [
                'status',
                'statusCriticality',
            ],
            TargetEntities   : [
                comments,
            ],
        },
    )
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
