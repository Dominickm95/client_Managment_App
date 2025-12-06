//
//  appState.h
//  Safety Education
//
//  Created by Dominick Mason on 11/3/25.
//


enum class ClientViewState {
    welcome = 0,
    ClientManagementMainView,
    ClientDetails
};

ClientViewState currentViewState = ClientViewState::welcome;

int selectedClientId = -1;

void setViewState (ClientViewState newState) {
    currentViewState = newState;
}

ClientViewState getViewState(){
    return currentViewState;
}
