import streamlit as st
from langgraph.checkpoint.memory import MemorySaver

from graph import build_graph


st.set_page_config(page_title="🚗 LangGraph Parking Assistant", page_icon="🚗", layout="wide")


@st.cache_resource
def load_app():
    graph = build_graph()
    memory = MemorySaver()
    return graph, memory


st.title("🤖 LangGraph Autonomous Parking Agent")
st.caption("Supabase + ML ranking + Weather/Traffic + Dynamic pricing")

with st.expander("Environment variables", expanded=False):
    st.write("Set these before running:")
    st.code("SUPABASE_URL=...\nSUPABASE_KEY=...\nGROQ_API_KEY=...")

graph, memory = load_app()

if "history" not in st.session_state:
    st.session_state.history = []

for role, msg in st.session_state.history:
    with st.chat_message(role):
        st.markdown(msg)

if prompt := st.chat_input("Ask about parking..."):
    st.session_state.history.append(("user", prompt))
    with st.chat_message("user"):
        st.markdown(prompt)

    with st.chat_message("assistant"):
        with st.spinner("Thinking with LangGraph..."):
            state = {"user_message": prompt}
            result = graph.invoke(state, config={"configurable": {"thread_id": "default"}})
            reply = result.get("final_response", "Sorry, I had trouble answering.")
            st.markdown(reply)
            # Show execution log
            logs = result.get("tool_results", []) or []
            if logs:
                with st.expander("Execution log", expanded=False):
                    for i, entry in enumerate(logs, 1):
                        st.markdown(f"**{i}. {entry.get('tool','')}**")
                        if entry.get("args"):
                            st.code(str(entry["args"]))
                        st.code(str(entry.get("result", {})))
            st.session_state.history.append(("assistant", reply))


