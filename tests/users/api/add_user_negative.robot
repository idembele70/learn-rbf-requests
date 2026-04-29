*** Settings ***
Library         Collections
Library         RequestsLibrary
Library         JSONLibrary
Resource        ${CURDIR}/../../config/env.resource
Resource        ${CURDIR}/../../shared/api_url.resource
Resource        ${CURDIR}/../add_user_utilities.resource

Suite Setup     Initialize Add User Negative Path Session

Test Tags       api    users    negative_path    regression


*** Variables ***
${SESSION_ALIAS}        add_user_negative_path_session
${CASE_ID_PREFIX}       TC_ADD_USER_
&{USERS}                &{EMPTY}
${DATA_FILE_PATH}       tests/users/data/add_user_negative_path_data.json


*** Test Cases ***
Reject Request When firstName Is Missing
    [Documentation]    Verify the API rejects a creation request when the firstName field is missing
    [Tags]    ${CASE_ID_PREFIX}101
    [Template]    Attempt Add User With Missing Required Field
    firstName
    # Dictionary Should Not Contain Key    ${response.json()}
    # TODO: Check with DB library if a user is not created in the db

Reject Request When lastName Is Missing
    [Documentation]     Verify the API rejects a creation request when the lastName field is missing.
    [Tags]    ${CASE_ID_PREFIX}102
    [Template]    Attempt Add User With Missing Required Field
    lastName
    # TODO: Check with DB library if a user is not created in the db

Reject Request When Email Is Missing
    [Documentation]    Verify the API rejects a creation request when the email field is missing.
    [Tags]    ${CASE_ID_PREFIX}103
    [Template]    Attempt Add User With Missing Required Field
    Email
    # TODO: Check with DB library if a user is not created in the db

Reject Request When Password Is Missing
    [Documentation]    Verify the API rejects a creation request when the password field is missing.
    [Tags]    ${CASE_ID_PREFIX}104
    [Template]    Attempt Add User With Missing Required Field
    password
    # TODO: Check with DB library if a user is not created in the db

Reject Email Already In Use (Duplicate)
    [Documentation]    ...
    [Tags]    ${CASE_ID_PREFIX}105
    [Setup]    Create User Using Test Unique ID
    ${user} =    Find User With Case ID
    ${response} =    Send Add User Request    ${user}    ${SESSION_ALIAS}
    Status Should Be 400 Bad Request    ${response}
    Response Dictionary Should Contain Value    ${response}    Email address is already in use
    # TODO: check with Database library if original user is not modified.
    [Teardown]    Delete User Using Test Unique ID


*** Keywords ***
Initialize Add User Negative Path Session
    [Documentation]    ...
    Create Session
    ...    alias=${SESSION_ALIAS}
    ...    url=${ADD_USER_URL}
    ${users} =    Load Users    ${DATA_FILE_PATH}
    Set Suite Variable    ${USERS}    ${users}

Find User With Case ID
    [Documentation]    ...
    ${case_id} =    Get Test Case Unique ID    ${CASE_ID_PREFIX}
    ${matches} =    Get Value From Json    ${USERS}    $[?(@.case_id=='${case_id}')]
    ${user} =    Get From List    ${matches}    0
    RETURN    ${user}

Get User
    [Documentation]    ...
    ${user} =    Find User With Case ID
    Remove From Dictionary    ${user}    case_id
    RETURN    ${user}

Response Dictionary Should Contain Value
    [Documentation]    ...
    [Arguments]    ${response}    ${value}
    ${error_message} =    Evaluate    $response.json()['message']
    Should Contain    ${error_message}    ${value}

Status Should Be 400 Bad Request
    [Documentation]    ...
    [Arguments]    ${response}
    Status Should Be    400    ${response}

Attempt Add User With Missing Required Field
    [Documentation]    ...
    [Arguments]    ${field_name}
    ${user} =    Find User With Case ID
    ${response} =    Send Add User Request    ${user}    ${SESSION_ALIAS}
    Status Should Be 400 Bad Request    ${response}
    Response Dictionary Should Contain Value    ${response}    ${field_name}

Create User Using Test Unique ID
    [Documentation]    ...
    ${user} =    Find User With Case ID
    Create User    ${user}

Delete User Using Test Unique ID
    [Documentation]    ...
    ${user} =    Find User With Case ID
    Delete User    ${user}
