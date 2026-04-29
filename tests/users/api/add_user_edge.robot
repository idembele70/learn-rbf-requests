*** Settings ***
Library             RequestsLibrary
Resource            ${CURDIR}/../../shared/api_url.resource
Resource            ${CURDIR}/../add_user_utilities.resource

Suite Setup         Initialize Add User Edge Case Sesion
Suite Teardown      Delete All Sessions

Test Tags           users    api    edge_case    regression


*** Variables ***
${CASE_ID_PREFIX}       TC_ADD_USER_
${SESSION_ALIAS}        add_user_edge_case_session
${DATA_FILE_PATH}       tests/users/data/add_user_edge_case_data.json
&{USERS}                &{EMPTY}


*** Test Cases ***
Do Not Accept Very Long Firstname And Lastname (Max Length)
    [Documentation]    Verify the API correctly handles names at a maximum reasonable length (e.g., 50 characters), or rejects them with a clear error if a limit exists.
    [Tags]    ${CASE_ID_PREFIX}201
    ${user} =    Find User With Case ID In Dictionary    ${users}    ${CASE_ID_PREFIX}
    ${response} =    Send Add User Request    ${user}    ${SESSION_ALIAS}
    Status Should Be    400    ${response}
    ${body} =    Set Variable    ${response.json()}
    ${expected_message} =    Get FirstName And LastName Too Long Error Message    ${user}
    Should Be Equal As Strings    ${expected_message}    ${body}[message]

Reject Firstname Exceeding Max Length
    [Documentation]    Verify that empty strings ("") are not considered valid values for required fields.
    [Tags]    ${CASE_ID_PREFIX}202
    ${user} =    Find User With Case ID In Dictionary    ${users}    ${CASE_ID_PREFIX}
    ${response} =    Send Add User Request    ${user}    ${SESSION_ALIAS}
    Status Should Be    400    ${response}
    ${body} =    Set Variable    ${response.json()}
    ${expected_message} =    Get FirstName Too Long Error Message    ${user}[firstName]
    Should Be Equal As Strings    ${body}[message]    ${expected_message}


*** Keywords ***
Initialize Add User Edge Case Sesion
    [Documentation]    ...
    Create Session
    ...    alias=${SESSION_ALIAS}
    ...    url=${ADD_USER_URL}
    ...    verify=${False}
    ${users} =    Load Users    ${DATA_FILE_PATH}
    Set Suite Variable    ${USERS}    ${users}

Get FirstName Too Long Error Message
    [Documentation]    ...
    [Arguments]    ${firstName}
    ${message} =    Set Variable    User validation failed: firstName: Path `firstName` (`${firstName}`) is longer than the maximum allowed length (20).
    RETURN   ${message} 

Get FirstName And LastName Too Long Error Message
    [Documentation]    ...
    [Arguments]    ${user}
    ${firstName} =    Set Variable    ${user}[firstName]
    ${lastName} =    Set Variable    ${user}[lastName]
    ${firstName_message} =    Get FirstName Too Long Error Message    ${firstName}
    ${message} =    Set Variable
    ...    ${firstName_message}, lastName: Path `lastName` (`${lastName}`) is longer than the maximum allowed length (20).
    RETURN    ${message}
