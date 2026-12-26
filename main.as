// =====================================================================
//  E-Reader for SCP: Containment Breach (Steam, 1.3.12.x)
//  Ported from SCP: CB - Ultimate Edition Reborn
//
//  Written against the Community Preservation Project scripting API
//  (AngelScript, early access): https://github.com/SCP-CB-CPP/Documentation
//
//  Controls (as requested):
//    mouse wheel up / down  -> previous / next page
//    right mouse button     -> back to the main page
//    keys 1 / 2 / 3         -> kept as an alternative
// =====================================================================

using namespace CB;
using namespace B3D;

// ---- item template names (must match Data/items.ini) ----------------
const string ITEM_READER   = "e_reader";
const string ITEM_READER20 = "e_reader20";
const string ITEM_ULTIMATE = "e_reader_ultimate";

// ---- per-run state ---------------------------------------------------
bool          g_open      = false;   // is the reader screen open?
int           g_page      = 0;       // 0 = main page, 1..n = scanned pages
array<string> g_pages;               // scanned paper texts
int           g_lastWheel = 0;       // last MouseZ() value (for delta)

CB::Sound@ g_sndPage  = null;
CB::Sound@ g_sndBeep  = null;

// ---- helpers ---------------------------------------------------------

bool IsReader(const CB::Item@ item) {
    if (item == null || item.Template == null) return false;
    string n = item.Template.Name;
    return (n == ITEM_READER || n == ITEM_READER20 || n == ITEM_ULTIMATE);
}

void PlayPageSound() {
    if (g_sndPage !is null) g_sndPage.Play();
}

void OpenReader() {
    g_open = true;
    g_page = 0;
    g_lastWheel = B3D::MouseZ;
}

void CloseReader() {
    g_open = false;
    g_page = 0;
}

void GoToPage(int page) {
    if (page < 0) page = 0;
    if (page > g_pages.length()) page = g_pages.length();
    if (page != g_page) {
        g_page = page;
        PlayPageSound();
    }
}

// ---- lifecycle -------------------------------------------------------

void Hook_Initialize() {
    // sounds are optional - the script works without them
    g_sndPage = CB::Sound::Load("SFX/Interact/Button.wav");
    g_sndBeep = CB::Sound::Load("SFX/Interact/Button.wav");
}

void Hook_Shutdown() {
    g_pages.resize(0);
    g_open = false;
}

// ---- item logic ------------------------------------------------------

// Called every frame for every item in the world / inventory.
bool Hook_UpdateItem(CB::Item@ item) {
    if (IsReader(item)) {
        // the reader "warms up" - simple on/off flag kept in State2
        if (item.State2 < 0.5) item.State2 = 1.0;
    }
    return false; // let the base game handle gravity etc.
}

// Called when the player selects an item from the inventory.
void Hook_SelectItem(CB::Item@ item) {
    if (IsReader(item)) OpenReader();
    else if (g_open) CloseReader();
}

// Combine: E-Reader + Paper  ->  scan the page.
void Hook_CombineItems(CB::Item@ dragged, CB::Item@ onto) {
    if (dragged == null || onto == null) return;

    CB::Item@ reader = null;
    CB::Item@ paper  = null;

    if (IsReader(dragged) && onto.Template.Name == "paper")      { reader = dragged; paper = onto; }
    else if (IsReader(onto) && dragged.Template.Name == "paper") { reader = onto;    paper = dragged; }

    if (reader == null) return;

    // one scan per paper; the text itself lives in the paper's State
    if (paper.State2 < 0.5) {
        paper.State2 = 1.0;
        g_pages.insertLast("Page " + (g_pages.length() + 1) + " - scanned document.");
        if (g_sndBeep !is null) g_sndBeep.Play();
    }

    OpenReader();
}

// SCP-914: Fine -> E-Reader 20, Very Fine -> E-Reader Ultimate.
bool Hook_Use914(CB::Item@ item, CB::SCP914::Setting setting, float x, float y, float z) {
    if (item == null || !IsReader(item)) return false;

    if (item.Template.Name == ITEM_READER && setting == CB::SCP914::Setting::Fine) {
        CB::Item::Create(ITEM_READER20, x, y, z);
        item.Remove();
        return true;
    }
    if (item.Template.Name != ITEM_ULTIMATE && setting == CB::SCP914::Setting::VeryFine) {
        CB::Item::Create(ITEM_ULTIMATE, x, y, z);
        item.Remove();
        return true;
    }
    return false;
}

// ---- input -----------------------------------------------------------

void Hook_Update() {
    CB::Item@ held = CB::Player::SelectedItem;

    // reader no longer in hand -> close the screen
    if (g_open && !IsReader(held)) {
        CloseReader();
        return;
    }
    if (!g_open || held == null) return;

    // mouse wheel: scroll pages
    int wheel = B3D::MouseZ;
    int delta = wheel - g_lastWheel;
    g_lastWheel = wheel;
    if (delta > 0)      GoToPage(g_page - 1);
    else if (delta < 0) GoToPage(g_page + 1);

    // right mouse button: back to the main page
    if (B3D::MouseHit(2)) GoToPage(0);

    // keyboard fallback: 1 = back, 2 = forward, 3 = main page
    if (B3D::KeyHit(2))  GoToPage(g_page - 1);
    if (B3D::KeyHit(3))  GoToPage(g_page + 1);
    if (B3D::KeyHit(4))  GoToPage(0);
}

// ---- HUD -------------------------------------------------------------

bool Hook_DrawHUD() {
    if (!g_open) return false;

    string title;
    CB::Item@ held = CB::Player::SelectedItem;
    if (held != null && held.Template != null) title = held.Template.DisplayName;
    else title = "E-Reader";

    B3D::Text(40, 20, title, 0, 0);

    if (g_page == 0) {
        B3D::Text(40, 60, "Pages scanned: " + g_pages.length(), 0, 0);
        B3D::Text(40, 80, "Wheel: scroll   RMB / 3: main page", 0, 0);
    } else if (g_page <= g_pages.length()) {
        B3D::Text(40, 60, g_pages[g_page - 1], 0, 0);
        B3D::Text(40, 300, "Page " + g_page + " / " + g_pages.length(), 0, 0);
    }

    return true;
}
