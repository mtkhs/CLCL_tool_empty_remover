/*
 * tool_empty_remover.c
 *
 * CLCL plugin: removes empty clipboard data (2 bytes) from history
 * and restores the previous item to the clipboard.
 */

/* Include Files */
#define _INC_OLE
#include <windows.h>
#undef  _INC_OLE

#include "../include/CLCLPlugin.h"

/* Define */
#define EMPTY_DATA_SIZE		2

/* Global Variables */
HINSTANCE hInst;

/*
 * DllMain
 */
int WINAPI DllMain(HINSTANCE hInstance, DWORD fdwReason, PVOID pvReserved)
{
	switch (fdwReason) {
	case DLL_PROCESS_ATTACH:
		hInst = hInstance;
		break;
	case DLL_PROCESS_DETACH:
		break;
	case DLL_THREAD_ATTACH:
	case DLL_THREAD_DETACH:
		break;
	}
	return TRUE;
}

/*
 * get_tool_info_w - enumerate available tool functions
 */
__declspec(dllexport) BOOL CALLBACK get_tool_info_w(const HWND hWnd, const int index, TOOL_GET_INFO *tgi)
{
	switch (index) {
	case 0:
		lstrcpy(tgi->title, TEXT("Empty Remover"));
		lstrcpy(tgi->func_name, TEXT("empty_remover"));
		lstrcpy(tgi->cmd_line, TEXT(""));
		tgi->call_type = CALLTYPE_ADD_HISTORY;
		return TRUE;
	}
	return FALSE;
}

/*
 * empty_remover - remove empty clipboard data from history
 *
 * tdi->di is TYPE_ITEM; actual format data is in tdi->di->child (TYPE_DATA).
 * Empty CF_UNICODETEXT = 2 bytes (null terminator only).
 * CLCL adds the item before calling this plugin, so we remove it from the list manually.
 */
__declspec(dllexport) int CALLBACK empty_remover(const HWND hWnd, TOOL_EXEC_INFO *tei, TOOL_DATA_INFO *tdi)
{
	DATA_INFO *hdi;
	DATA_INFO *empty_item;

	if (!(tei->call_type & CALLTYPE_ADD_HISTORY)) {
		return TOOL_SUCCEED;
	}

	/* tdi->di is TYPE_ITEM; actual format data is in tdi->di->child (TYPE_DATA) */
	if (tdi->di == NULL || tdi->di->child == NULL || tdi->di->child->data == NULL) {
		return TOOL_SUCCEED;
	}

	/* Empty CF_UNICODETEXT = 2 bytes (null terminator only) */
	if (GlobalSize(tdi->di->child->data) != EMPTY_DATA_SIZE) {
		return TOOL_SUCCEED;
	}

	hdi = (DATA_INFO *)SendMessage(hWnd, WM_HISTORY_GET_ROOT, 0, 0);
	if (hdi == NULL || hdi->child == NULL) {
		return TOOL_SUCCEED;
	}

	/* Remove empty item from the head of the history list */
	empty_item = hdi->child;
	hdi->child = empty_item->next;
	empty_item->next = NULL;

	/* Free the empty item */
	SendMessage(hWnd, WM_ITEM_FREE, 0, (LPARAM)empty_item);

	/* Restore the previous valid item (now at head) to clipboard */
	if (hdi->child != NULL) {
		SendMessage(hWnd, WM_ITEM_TO_CLIPBOARD, 0, (LPARAM)hdi->child);
	}

	SendMessage(hWnd, WM_HISTORY_CHANGED, 0, 0);
	return TOOL_SUCCEED;
}
/* End of source */
